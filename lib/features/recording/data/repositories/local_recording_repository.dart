import 'dart:async';

import 'package:drift/drift.dart';

import '../../../../core/config/upload_retry_policy.dart';
import '../../../../core/database/app_database.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/pending_metadata_field.dart';
import '../../domain/entities/review_flag.dart';
import '../../domain/upload_refusal.dart';
import '../../domain/upload_stop_cause.dart';
import '../local_recording_entity_to_companion.dart';
import '../local_recording_to_entity.dart';
import '../recording_file_path.dart';
import '../shown_to.dart';

/// The columns that put a row back in the upload queue.
///
/// All three, because the status alone leaves the row queued but refused: a
/// stale `retryCount` is still the spent budget the drain's eligibility filter
/// rejects, and a stale `lastRetryAt` still falls inside its backoff window.
/// Shared by [LocalRecordingRepository.resetRetryCount] (one row, by id) and
/// [LocalRecordingRepository.requeueFailedUploads] (a project's failures, in
/// one write) so the two cannot drift apart.
const _requeueCompanion = LocalRecordingsCompanion(
  uploadStatus: Value('local'),
  retryCount: Value(0),
  lastRetryAt: Value(null),
  uploadStopCause: Value(null),
);

const _missingFile = 'failed_missing_file';

bool owesAudio(LocalRecording row) => decodePendingMetadataFields(
  row.pendingMetadataJson,
).contains(PendingMetadataField.audio);

String? uploadSenderOf(LocalRecording row) =>
    owesAudio(row) ? null : row.userId;

class LocalRecordingRepository {
  final AppDatabase _db;

  LocalRecordingRepository(this._db);

  final _metadataSenders = <String, Future<void>>{};

  Future<T> sendingMetadataOf<T>(String id, Future<T> Function() send) {
    final sending = (_metadataSenders[id] ?? Future<void>.value()).then(
      (_) => send(),
    );
    final done = sending.then<void>((_) {}, onError: (Object _) {});
    _metadataSenders[id] = done;
    unawaited(
      done.whenComplete(() {
        if (identical(_metadataSenders[id], done)) _metadataSenders.remove(id);
      }),
    );
    return sending;
  }

  Future<void> insertRecording(LocalRecordingsCompanion data) async {
    await _db.into(_db.localRecordings).insert(data);
  }

  /// Persists a freshly captured recording from its domain entity. Delegates to
  /// [localRecordingEntityToCompanion], which drops empty optional metadata and
  /// leaves the DB-managed columns to their Drift defaults. See ENG-192,
  /// ENG-201.
  Future<void> saveRecording(LocalRecordingEntity entity) async {
    await insertRecording(localRecordingEntityToCompanion(entity));
  }

  /// Inserts [data], or updates the row in place when its primary key already
  /// exists. Columns absent from [data] are left untouched, so an in-progress
  /// upload's resume state (`resumableSessionUri`, `uploadedBytes`) survives a
  /// retry that reuses the same id.
  Future<void> upsertRecording(LocalRecordingsCompanion data) async {
    await _db.into(_db.localRecordings).insertOnConflictUpdate(data);
  }

  Future<List<LocalRecording>> getAllRecordings(String projectId) async {
    return (_db.select(_db.localRecordings)
          ..where((t) => t.projectId.equals(projectId))
          ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]))
        .get();
  }

  Future<List<String>> latestStorytellerIds(String projectId) async {
    final t = _db.localRecordings;
    final latest = t.recordedAt.max();
    final query = _db.selectOnly(t)
      ..addColumns([t.storytellerId, latest])
      ..where(
        t.projectId.equals(projectId) &
            t.storytellerId.isNotNull() &
            t.id.isNotExp(t.serverId),
      )
      ..groupBy([t.storytellerId])
      ..orderBy([OrderingTerm.desc(latest)]);
    final rows = await query.get();
    return [for (final row in rows) row.read(t.storytellerId)!];
  }

  Future<LocalRecording?> getRecordingById(String id) async {
    return (_db.select(
      _db.localRecordings,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<LocalRecording?> getRecordingByServerId(String serverId) async {
    return (_db.select(
      _db.localRecordings,
    )..where((t) => t.serverId.equals(serverId))).getSingleOrNull();
  }

  /// One-shot, row-decoupled analogue of [getRecordingById]: projects to the
  /// domain entity so callers (the trim editor load path) never see a Drift
  /// row. See ENG-202.
  Future<LocalRecordingEntity?> getRecordingEntityById(String id) async {
    final row = await getRecordingById(id);
    return row == null ? null : _fromRow(row);
  }

  /// Row-decoupled analogue of [getRecordingByServerId]. See ENG-202.
  Future<LocalRecordingEntity?> getRecordingEntityByServerId(
    String serverId,
  ) async {
    final row = await getRecordingByServerId(serverId);
    return row == null ? null : _fromRow(row);
  }

  /// Watches a single recording as the row-decoupled domain entity. Maps before
  /// `.distinct()` so dedup runs on [LocalRecordingEntity]'s value equality —
  /// the detail watch stream consumes this (ENG-199/ENG-200). See ENG-195.
  Stream<LocalRecordingEntity?> watchRecordingEntityById(
    String id,
    String? viewerId,
  ) {
    return (_db.select(_db.localRecordings)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : entityShownTo(row, viewerId))
        .distinct();
  }

  Future<bool> updateRecording(String id, LocalRecordingsCompanion data) async {
    final rows = await (_db.update(
      _db.localRecordings,
    )..where((t) => t.id.equals(id))).write(data);
    return rows > 0;
  }

  Future<bool> updateRecordingIfUnchanged(
    LocalRecording seen,
    LocalRecordingsCompanion data,
  ) => _db.transaction(() async {
    if (await getRecordingById(seen.id) != seen) return false;
    return updateRecording(seen.id, data);
  });

  // Typed classification/metadata writes (ENG-194): the detail screen used to
  // build these companions inline in the presentation layer. The null handling
  // is load-bearing and intentionally NOT unified — `classify` omits a null
  // register (Value.absent, preserve), while `moveCategory`/secondary write
  // null (clear).

  Future<bool> setStoryteller(String id, {required String? storytellerId}) {
    return updateRecording(
      id,
      LocalRecordingsCompanion(
        storytellerId: storytellerId == null
            ? const Value(null)
            : Value(storytellerId),
      ),
    );
  }

  Future<bool> dropStoryteller(String id, Set<String> storytellerIds) async {
    final rows =
        await (_db.update(_db.localRecordings)..where(
              (t) => t.id.equals(id) & t.storytellerId.isIn(storytellerIds),
            ))
            .write(const LocalRecordingsCompanion(storytellerId: Value(null)));
    return rows > 0;
  }

  Future<bool> updateDescription(String id, String description) {
    return updateRecording(
      id,
      LocalRecordingsCompanion(description: Value(description)),
    );
  }

  Future<bool> updateCleaningStatus(String id, String cleaningStatus) {
    return updateRecording(
      id,
      LocalRecordingsCompanion(cleaningStatus: Value(cleaningStatus)),
    );
  }

  Future<bool> moveCategory(
    String id, {
    required String genreId,
    required String? subcategoryId,
    required bool clearSecondary,
    String? registerId,
    ({String? genreId, String? subcategoryId, String? registerId})? secondary,
  }) {
    Value<String?> write(String? value) => clearSecondary
        ? const Value(null)
        : secondary == null
        ? const Value.absent()
        : Value(value);
    return updateRecording(
      id,
      LocalRecordingsCompanion(
        genreId: Value(genreId),
        subcategoryId: Value(subcategoryId),
        registerId: registerId != null
            ? Value(registerId)
            : const Value.absent(),
        secondaryGenreId: write(secondary?.genreId),
        secondarySubcategoryId: write(secondary?.subcategoryId),
        secondaryRegisterId: write(secondary?.registerId),
      ),
    );
  }

  Future<bool> classify(
    String id, {
    required String genreId,
    String? subcategoryId,
    String? registerId,
    String? secondaryGenreId,
    String? secondarySubcategoryId,
    String? secondaryRegisterId,
    bool leaveSecondary = false,
  }) {
    Value<String?> secondary(String? value) =>
        leaveSecondary ? const Value.absent() : Value(value);
    return updateRecording(
      id,
      LocalRecordingsCompanion(
        genreId: Value(genreId),
        subcategoryId: Value(subcategoryId),
        registerId: registerId != null
            ? Value(registerId)
            : const Value.absent(),
        secondaryGenreId: secondary(secondaryGenreId),
        secondarySubcategoryId: secondary(secondarySubcategoryId),
        secondaryRegisterId: secondary(secondaryRegisterId),
      ),
    );
  }

  Future<bool> updateSecondaryClassification(
    String id, {
    String? genreId,
    String? subcategoryId,
    String? registerId,
  }) {
    return updateRecording(
      id,
      LocalRecordingsCompanion(
        secondaryGenreId: Value(genreId),
        secondarySubcategoryId: Value(subcategoryId),
        secondaryRegisterId: Value(registerId),
      ),
    );
  }

  Future<int> reassignStorytellerId({
    required String fromId,
    required String toId,
  }) async {
    return (_db.update(_db.localRecordings)
          ..where((t) => t.storytellerId.equals(fromId)))
        .write(LocalRecordingsCompanion(storytellerId: Value(toId)));
  }

  Future<int> clearStoryteller(List<String> storytellerIds) {
    return (_db.update(_db.localRecordings)
          ..where((t) => t.storytellerId.isIn(storytellerIds)))
        .write(const LocalRecordingsCompanion(storytellerId: Value(null)));
  }

  Future<bool> deleteRecording(String id) async {
    final rows = await (_db.delete(
      _db.localRecordings,
    )..where((t) => t.id.equals(id))).go();
    return rows > 0;
  }

  Future<bool> deleteRecordingIfSent(String id, String serverId) async {
    final rows =
        await (_db.delete(_db.localRecordings)..where(
              (t) =>
                  t.id.equals(id) &
                  t.serverId.equals(serverId) &
                  t.uploadStatus.isIn(const ['uploaded', 'verified']),
            ))
            .go();
    return rows > 0;
  }

  Future<List<LocalRecording>> getPendingUploadsOf(String? userId) async {
    if (userId == null) return [];
    final rows =
        await (_db.select(_db.localRecordings)
              ..where(
                (t) =>
                    t.uploadStatus.isIn(willSendStatuses) &
                    t.userId.equals(userId),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return rows.where((r) => uploadSenderOf(r) == userId).toList();
  }

  Future<int> countUnsentOf(String userId) async {
    final count = _db.localRecordings.id.count();
    final row =
        await (_db.selectOnly(_db.localRecordings)
              ..addColumns([count])
              ..where(
                _db.localRecordings.userId.equals(userId) &
                    _db.localRecordings.uploadStatus.isIn({
                      ...willSendStatuses,
                      ...stoppedUploadStatuses,
                    }),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> countStoppedOf(String userId) async {
    final count = _db.localRecordings.id.count();
    final row =
        await (_db.selectOnly(_db.localRecordings)
              ..addColumns([count])
              ..where(
                _db.localRecordings.userId.equals(userId) &
                    _db.localRecordings.uploadStatus.isIn(
                      stoppedUploadStatuses,
                    ),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<int> countWebUploadingOf(String userId) async {
    final count = _db.localRecordings.id.count();
    final row =
        await (_db.selectOnly(_db.localRecordings)
              ..addColumns([count])
              ..where(
                _db.localRecordings.userId.equals(userId) &
                    _db.localRecordings.uploadStatus.equals('web_uploading'),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Stream<void> watchChanges() =>
      _db.tableUpdates(TableUpdateQuery.onTable(_db.localRecordings));

  Future<List<LocalRecording>> getPendingWebUploads() =>
      _pendingWebUploads().get();

  Stream<List<LocalRecording>> watchPendingWebUploads() =>
      _pendingWebUploads().watch();

  SimpleSelectStatement<$LocalRecordingsTable, LocalRecording>
  _pendingWebUploads() => _db.select(_db.localRecordings)
    ..where((t) => t.uploadStatus.equals('web_uploading'))
    ..orderBy([
      (t) => OrderingTerm.asc(t.createdAt),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// Where the audio of every upload waiting to resume is stored.
  ///
  /// One query per caller, not one per key: the startup sweep asks once and
  /// checks the whole store against the answer. Rows written before ENG-427,
  /// and web imports whose bytes were never in storage, carry an empty path
  /// and contribute nothing — there is no key to spare.
  Future<Set<String>> getPendingWebUploadKeys() async {
    final pending = await getPendingWebUploads();
    return pending
        .map((r) => r.localFilePath)
        .where((path) => path.isNotEmpty)
        .toSet();
  }

  /// Recordings of [projectId] owned by [userId] that the server does not have
  /// yet, counted once each.
  ///
  /// The home total used to add the upload queue to
  /// [getLocalUnclassifiedStats]; those sets overlap (a `local` unclassified row
  /// is in both) and together still miss the terminal `failed_*` states, which
  /// are neither retryable nor unclassified. See ENG-355.
  Future<({int count, double durationSeconds})> getLocalOnlyStats(
    String projectId,
    String userId,
  ) async {
    final countExpr = _db.localRecordings.id.count();
    final durationExpr = _db.localRecordings.durationSeconds.sum();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([countExpr, durationExpr])
      ..where(_onlyOnDevice(projectId, userId));
    final row = await query.getSingle();
    return (
      count: row.read(countExpr) ?? 0,
      durationSeconds: row.read(durationExpr) ?? 0.0,
    );
  }

  Future<Map<String, double>> getLocalOnlySecondsByGenre(
    String projectId,
    String userId,
  ) async {
    final genreId = _db.localRecordings.genreId;
    final durationExpr = _db.localRecordings.durationSeconds.sum();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([genreId, durationExpr])
      ..where(_onlyOnDevice(projectId, userId))
      ..groupBy([genreId]);
    return {
      for (final row in await query.get())
        row.read(genreId)!: row.read(durationExpr) ?? 0.0,
    };
  }

  Expression<bool> _onlyOnDevice(String projectId, String userId) =>
      _db.localRecordings.projectId.equals(projectId) &
      _db.localRecordings.userId.equals(userId) &
      _db.localRecordings.uploadStatus.equals('uploaded').not() &
      _db.localRecordings.uploadStatus.equals('verified').not();

  Future<({int count, double durationSeconds})> getLocalUnclassifiedStats(
    String projectId,
    String userId,
  ) async {
    final countExpr = _db.localRecordings.id.count();
    final durationExpr = _db.localRecordings.durationSeconds.sum();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([countExpr, durationExpr])
      ..where(
        _db.localRecordings.projectId.equals(projectId) &
            _db.localRecordings.userId.equals(userId) &
            (_db.localRecordings.genreId.equals(kUnclassifiedGenreId) |
                _db.localRecordings.registerId.isNull()) &
            _db.localRecordings.uploadStatus.equals('uploaded').not() &
            _db.localRecordings.uploadStatus.equals('verified').not(),
      );
    final row = await query.getSingle();
    return (
      count: row.read(countExpr) ?? 0,
      durationSeconds: row.read(durationExpr) ?? 0.0,
    );
  }

  Expression<bool> get _parkedForMissingDescription =>
      _db.localRecordings.uploadStatus.equals('failed_description') &
      (_db.localRecordings.description.isNull() |
          _db.localRecordings.description.trim().equals(''));

  Future<List<String>> getStoppedUploadIds(
    String projectId,
    String userId,
  ) async {
    final rows =
        await (_db.selectOnly(_db.localRecordings)
              ..addColumns([_db.localRecordings.id])
              ..where(
                _db.localRecordings.projectId.equals(projectId) &
                    _db.localRecordings.userId.equals(userId) &
                    _db.localRecordings.uploadStatus.isIn(
                      stoppedUploadStatuses,
                    ) &
                    _parkedForMissingDescription.not(),
              ))
            .get();
    return [for (final row in rows) row.read(_db.localRecordings.id)!];
  }

  Future<int> countLocalNeedingDetails(String projectId, String userId) async {
    final countExpr = _db.localRecordings.id.count();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([countExpr])
      ..where(
        _db.localRecordings.projectId.equals(projectId) &
            _db.localRecordings.userId.equals(userId) &
            (_db.localRecordings.genreId.equals(kUnclassifiedGenreId) |
                _db.localRecordings.registerId.isNull() |
                _db.localRecordings.reviewFlagsJson.equals('[]').not() |
                _parkedForMissingDescription) &
            _db.localRecordings.uploadStatus.equals('uploaded').not() &
            _db.localRecordings.uploadStatus.equals('verified').not(),
      );
    final row = await query.getSingle();
    return row.read(countExpr) ?? 0;
  }

  Future<bool> markAsUploading(String id) async {
    final rows =
        await (_db.update(
          _db.localRecordings,
        )..where((t) => t.id.equals(id))).write(
          const LocalRecordingsCompanion(
            uploadStatus: Value('uploading'),
            uploadStopCause: Value(null),
          ),
        );
    return rows > 0;
  }

  Future<bool> markAsUploaded(
    String id,
    String serverId,
    String? gcsUrl,
    DateTime uploadedAt,
  ) async {
    final rows =
        await (_db.update(
          _db.localRecordings,
        )..where((t) => t.id.equals(id))).write(
          LocalRecordingsCompanion(
            uploadStatus: const Value('uploaded'),
            serverId: Value(serverId),
            gcsUrl: Value(gcsUrl),
            uploadedAt: Value(uploadedAt),
            uploadStopCause: const Value(null),
          ),
        );
    return rows > 0;
  }

  Future<List<LocalRecording>> getAllLocalRecordings() async {
    return (_db.select(
      _db.localRecordings,
    )..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])).get();
  }

  Future<int> countRecordings(String projectId) async {
    final count = _db.localRecordings.id.count();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([count])
      ..where(_db.localRecordings.projectId.equals(projectId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  Future<double> totalDuration(String projectId) async {
    final sum = _db.localRecordings.durationSeconds.sum();
    final query = _db.selectOnly(_db.localRecordings)
      ..addColumns([sum])
      ..where(_db.localRecordings.projectId.equals(projectId));
    final result = await query.getSingle();
    return result.read(sum) ?? 0.0;
  }

  /// Removes exactly [ids] in one statement, so a cache clear is a single pass
  /// over the table instead of one round trip per row.
  Future<int> deleteRecordingsByIds(List<String> ids) async {
    if (ids.isEmpty) return 0;
    return (_db.delete(_db.localRecordings)..where((t) => t.id.isIn(ids))).go();
  }

  /// Hands every retryable failure [userId] left in [projectId] back to the
  /// upload queue, as one write. Returns how many rows moved.
  ///
  /// This replaced a hard delete (ENG-404): a failed upload is by definition
  /// one the server never received, so the audio exists only here and deleting
  /// it is the one thing the action must not do.
  ///
  /// Writes [_requeueCompanion], the same columns [resetRetryCount] writes for
  /// a single row. One `UPDATE` rather than a per-row loop through
  /// `SyncNotifier.resetAndRetry`, which drains as it goes and would fan out N
  /// passes against a guard that admits one.
  ///
  /// Scoped to the statuses a bare retry can still move: the two budget
  /// failures, the server's refusals of the audio, and a missing file that is
  /// back ([requeueFilesBackOf]). `failed_conflict` and `failed_description`
  /// would be refused identically until the user fixes the title or the
  /// description. Each has its own banner leading to its own way out.
  Future<int> requeueFailedUploads(String projectId, String userId) async {
    final filesBack = await requeueFilesBackOf(userId, projectId: projectId);
    final failures =
        await (_db.update(_db.localRecordings)..where(
              (t) =>
                  t.projectId.equals(projectId) &
                  t.userId.equals(userId) &
                  (t.uploadStatus.equals('failed') |
                      t.uploadStatus.equals('failed_exhausted') |
                      t.uploadStatus.isIn(refusalStatuses)),
            ))
            .write(_requeueCompanion);
    return filesBack + failures;
  }

  Future<int> requeueFilesBackOf(String? userId, {String? projectId}) async {
    if (userId == null) return 0;
    final parked =
        await (_db.select(_db.localRecordings)..where(
              (t) =>
                  t.uploadStatus.equals(_missingFile) &
                  t.userId.equals(userId) &
                  (projectId == null
                      ? const Constant(true)
                      : t.projectId.equals(projectId)),
            ))
            .get();
    var requeued = 0;
    for (final row in parked.where((r) => uploadSenderOf(r) == userId)) {
      if (await resolveRecordingFile(row.localFilePath) == null) continue;
      requeued +=
          await (_db.update(_db.localRecordings)..where(
                (t) =>
                    t.id.equals(row.id) & t.uploadStatus.equals(_missingFile),
              ))
              .write(_requeueCompanion);
    }
    return requeued;
  }

  Future<int> requeueExhaustedOf(String userId) {
    return (_db.update(_db.localRecordings)..where(
          (t) =>
              t.userId.equals(userId) &
              t.uploadStatus.equals('failed_exhausted'),
        ))
        .write(_requeueCompanion);
  }

  Future<bool> resetRetryCount(String id) async {
    final rows = await (_db.update(
      _db.localRecordings,
    )..where((t) => t.id.equals(id))).write(_requeueCompanion);
    return rows > 0;
  }

  /// Hands rows orphaned in `uploading` (the app died mid-upload) back to the
  /// queue at startup. Only [uploadStatus] is rewritten — retry budget and the
  /// resumable offset survive, so the upload resumes instead of restarting.
  /// Target `local` (not `failed`) because a crash mid-transfer is not a
  /// failure: `failed` would label a resumable row as one in the list and the
  /// detail screen, and would expose it to [requeueFailedUploads], which resets
  /// the very budget and backoff state this method preserves.
  Future<int> resetStuckUploading() async {
    return (_db.update(_db.localRecordings)
          ..where((t) => t.uploadStatus.equals('uploading')))
        .write(const LocalRecordingsCompanion(uploadStatus: Value('local')));
  }

  Future<void> claimUnowned(String userId) => _db.transaction(() async {
    await (_db.update(_db.localRecordings)..where(
          (t) =>
              t.userId.isNull() &
              t.uploadStatus.isIn(const ['uploaded', 'verified']).not(),
        ))
        .write(LocalRecordingsCompanion(userId: Value(userId)));
    await (_db.update(_db.localRecordings)..where(
          (t) =>
              t.metadataEditedByUserId.isNull() &
              t.metadataSyncStatus.equals(MetadataSyncStatus.synced).not() &
              t.serverId.isNotNull() &
              t.serverId.equals('').not(),
        ))
        .write(LocalRecordingsCompanion(metadataEditedByUserId: Value(userId)));
  });

  /// Stores what the server says the recording still owes (ENG-379).
  ///
  /// Its own write rather than a field on the typed metadata writes: the flags
  /// are the server's answer, not the user's edit, and the two arrive from
  /// different places at different times.
  Future<bool> updateReviewFlags(String id, List<ReviewFlag> flags) {
    return updateRecording(
      id,
      LocalRecordingsCompanion(
        reviewFlagsJson: Value(encodeReviewFlags(flags)),
      ),
    );
  }

  // Metadata outbox (ENG-403). An edit made while the server was unreachable is
  // already on the local row; these remember that the server is still owed it.
  // The stored set names fields, never values — the drain reads the values back
  // off the row, so successive edits collapse into one write.

  /// Records that [fields] were edited on this device with the server out of
  /// reach.
  ///
  /// Unions with whatever is already owed, and hands the row a fresh budget: a
  /// new edit is a new intent, so it must also lift a terminal status. That is
  /// the exit from a title clash — the rename is what makes the row drainable
  /// again, exactly as `resetRetryCount` is for `failed_conflict` uploads.
  ///
  /// Read-modify-write in one transaction so two mutations racing on the same
  /// recording cannot drop one another's field.
  Future<void> markMetadataPending(
    String id,
    Set<PendingMetadataField> fields, {
    required String? editedBy,
  }) async {
    if (fields.isEmpty) return;
    await _db.transaction(() async {
      final row = await getRecordingById(id);
      if (row == null) return;
      final merged = decodePendingMetadataFields(row.pendingMetadataJson)
        ..addAll(fields);
      await updateRecording(
        id,
        LocalRecordingsCompanion(
          pendingMetadataJson: Value(encodePendingMetadataFields(merged)),
          metadataSyncStatus: const Value(MetadataSyncStatus.pending),
          metadataRetryCount: const Value(0),
          metadataLastRetryAt: const Value(null),
          metadataEditedByUserId: Value(editedBy),
        ),
      );
    });
  }

  Future<bool> oweEditsSince(
    LocalRecording sent, {
    required String? editedBy,
  }) async {
    final now = await getRecordingById(sent.id);
    if (now == null) return false;
    final edited = _editedBetween(sent, now);
    await markMetadataPending(sent.id, edited, editedBy: editedBy);
    return edited.isNotEmpty;
  }

  /// Drops [fields] from what the row owes — the server just took them. Leaves
  /// the row queued when something else is still outstanding, so a partial push
  /// never looks complete.
  Future<void> clearPendingMetadataFields(
    String id,
    Set<PendingMetadataField> fields,
  ) async {
    await _db.transaction(() async {
      final row = await getRecordingById(id);
      if (row == null) return;
      await _writeRemainingPending(
        row,
        decodePendingMetadataFields(row.pendingMetadataJson)..removeAll(fields),
      );
    });
  }

  /// Compare-and-clear, for the drain: settles only the [fields] whose value on
  /// the row is still the one that went to the wire.
  ///
  /// [sent] is the row the request was built from. An edit landing while the
  /// PATCH is in flight leaves the server holding the older value and the
  /// device showing the newer one, so clearing what was *sent* rather than what
  /// is still *unchanged* would strand the two apart with nothing left to
  /// reconcile them — the same silent divergence the outbox exists to end, in a
  /// narrower window. The window is the bad one: the drain fires on reconnect,
  /// which is exactly when the link is poor and the user is still editing.
  ///
  /// The comparison is per field, so a racing rename does not keep an unrelated
  /// cleaning edit owed. It re-reads inside the transaction that does the write,
  /// so the comparison cannot itself go stale.
  Future<void> clearPushedMetadataFields(
    String id,
    Set<PendingMetadataField> fields,
    LocalRecording sent,
  ) async {
    await _db.transaction(() async {
      final row = await getRecordingById(id);
      if (row == null) return;
      final settled = fields
          .where((f) => _pendingValueOf(row, f) == _pendingValueOf(sent, f))
          .toSet();
      await _writeRemainingPending(
        row,
        decodePendingMetadataFields(row.pendingMetadataJson)
          ..removeAll(settled),
      );
    });
  }

  /// The value the outbox would send for [field], used to tell an edit that
  /// landed mid-flight from one that did not. The secondary triple compares as
  /// a record because the three columns are owed, sent and cleared together.
  static Object? _pendingValueOf(
    LocalRecording row,
    PendingMetadataField field,
  ) => switch (field) {
    PendingMetadataField.title => row.title,
    PendingMetadataField.description => row.description,
    PendingMetadataField.genre => row.genreId,
    PendingMetadataField.subcategory => row.subcategoryId,
    PendingMetadataField.register => row.registerId,
    PendingMetadataField.secondary => (
      row.secondaryGenreId,
      row.secondarySubcategoryId,
      row.secondaryRegisterId,
    ),
    PendingMetadataField.cleaningStatus => row.cleaningStatus,
    PendingMetadataField.audio => (
      row.durationSeconds,
      row.fileSizeBytes,
      row.localFilePath,
    ),
    PendingMetadataField.storyteller => row.storytellerId,
  };

  /// Writes what is left owed after a clear.
  ///
  /// A clear is not a new intent, so it never lifts a terminal verdict: a row
  /// retired under `failed_forbidden` that has one of its *other* fields
  /// settled stays retired, with its reason and its spent budget intact.
  /// Rewriting `pending` here would erase the reason and put the row back in
  /// the queue with nothing left to spend — retired again on its first failure.
  /// Only [markMetadataPending] revives a row, and it says so: with a fresh
  /// budget. Leaving the status absent is what expresses that, since the row is
  /// either already `pending` (stays) or terminal (stays).
  ///
  /// Nothing owed is the one case that does reset: there is no verdict left to
  /// keep about an empty set.
  Future<void> _writeRemainingPending(
    LocalRecording row,
    Set<PendingMetadataField> remaining,
  ) async {
    await updateRecording(
      row.id,
      LocalRecordingsCompanion(
        pendingMetadataJson: Value(encodePendingMetadataFields(remaining)),
        metadataSyncStatus: remaining.isEmpty
            ? const Value(MetadataSyncStatus.synced)
            : const Value.absent(),
        metadataRetryCount: remaining.isEmpty
            ? const Value(0)
            : const Value.absent(),
        metadataLastRetryAt: remaining.isEmpty
            ? const Value(null)
            : const Value.absent(),
      ),
    );
  }

  /// Watches every recording that still owes the server a metadata write, keyed
  /// by *both* ids so a caller can look one up whichever it is holding
  /// (ENG-405).
  ///
  /// The list holds the server's projection of any recording the server knows
  /// about, and that projection is `synced` by construction — which is every
  /// recording that can owe an edit, since the outbox requires a `serverId`. So
  /// the list cannot read this off what it fetched; it has to read it here.
  ///
  /// A stream rather than a one-shot read because the point is that the mark
  /// clears itself: the drain runs, the row returns to `synced`, and the screen
  /// follows without a refetch to trigger it. Deduped on value, because a
  /// `watch` over this table re-runs on every unrelated write — an upload's
  /// byte counter among them — and each of those would otherwise rebuild the
  /// whole list.
  Stream<Map<String, MetadataOutboxEntry>> watchMetadataOutbox(String? userId) {
    if (userId == null) return Stream.value(const {});
    return (_db.select(_db.localRecordings)..where(
          (t) =>
              _changedBy(t, userId) &
              t.metadataSyncStatus.equals(MetadataSyncStatus.synced).not(),
        ))
        .watch()
        .map((rows) => _keyedByBothIds(rows, _outboxEntry))
        .distinct(_sameEntries);
  }

  /// What the device says about every recording the server knows whose new
  /// audio the server has not confirmed, keyed by both ids like
  /// [watchMetadataOutbox]. The server lists only uploaded recordings, so a row
  /// here that matches a listed copy is a resend; a first upload in flight
  /// matches only the device's own row. The list shows the server's copy, and a refused, queued or
  /// failed resend leaves that copy untouched.
  Stream<Map<String, UnsettledUpload>> watchUnsettledUploads(String? userId) {
    if (userId == null) return Stream.value(const {});
    return (_db.select(_db.localRecordings)..where(
          (t) =>
              _changedBy(t, userId) &
              t.uploadStatus.isIn(const ['uploaded', 'verified']).not(),
        ))
        .watch()
        .map((rows) => _keyedByBothIds(rows, _unsettledUpload))
        .distinct(_sameEntries);
  }

  static Expression<bool> _changedBy($LocalRecordingsTable t, String userId) =>
      t.metadataEditedByUserId.equals(userId) |
      (t.metadataEditedByUserId.isNull() & t.userId.equals(userId));

  static Map<String, V> _keyedByBothIds<V>(
    List<LocalRecording> rows,
    V Function(LocalRecording row) valueOf,
  ) {
    final byKey = <String, V>{};
    for (final row in rows) {
      final value = valueOf(row);
      byKey[row.id] = value;
      final serverId = row.serverId;
      if (serverId != null && serverId.isNotEmpty) byKey[serverId] = value;
    }
    return byKey;
  }

  static UnsettledUpload _unsettledUpload(LocalRecording row) => (
    status: row.uploadStatus,
    deviceId: row.id,
    uploadedBytes: row.uploadedBytes,
    resumableSessionUri: row.resumableSessionUri,
  );

  static MetadataOutboxEntry _outboxEntry(LocalRecording row) =>
      (status: row.metadataSyncStatus, fieldsJson: row.pendingMetadataJson);

  static bool _sameEntries<V>(Map<String, V> a, Map<String, V> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  /// Rows the server is owed a metadata write for, oldest first.
  ///
  /// The `serverId` clause is the correctness condition, not a defence: without
  /// one there is nothing to PATCH, because the recording's metadata rides along
  /// on the upload's create call instead. Ordering matches
  /// [getPendingUploadsOf] — `createdAt` is enqueue time, `id` the tiebreaker.
  Future<List<LocalRecording>> getPendingMetadataSyncsOf(String? userId) async {
    if (userId == null) return [];
    return (_db.select(_db.localRecordings)
          ..where(
            (t) =>
                t.metadataSyncStatus.equals(MetadataSyncStatus.pending) &
                t.serverId.isNotNull() &
                t.serverId.equals('').not() &
                t.metadataEditedByUserId.equals(userId),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  /// Spends one metadata retry, and retires the row when that was the last one.
  ///
  /// The ceiling is decided here for the same reason [markAsFailed] decides the
  /// upload's: this is where the count is read, so the invariant holds whatever
  /// threw and wherever. The owed fields are deliberately kept on a retired row
  /// — the user still typed that edit, and the row is what the screen reads to
  /// say what is stuck.
  Future<void> markMetadataSyncFailed(String id) async {
    await _db.transaction(() async {
      final row = await getRecordingById(id);
      if (row == null) return;
      final spent = row.metadataRetryCount + 1;
      await updateRecording(
        id,
        LocalRecordingsCompanion(
          metadataSyncStatus: Value(
            spent >= kMaxUploadRetries
                ? MetadataSyncStatus.failedExhausted
                : MetadataSyncStatus.pending,
          ),
          metadataRetryCount: Value(spent),
          metadataLastRetryAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Parks the row outside the metadata queue under [status], for a refusal
  /// that was never about the budget. Spends the budget to match, so nothing
  /// downstream reads a retired row as having attempts left.
  Future<void> markMetadataSyncTerminal(
    String id, {
    required String status,
  }) async {
    await updateRecording(
      id,
      LocalRecordingsCompanion(
        metadataSyncStatus: Value(status),
        metadataRetryCount: const Value(kMaxUploadRetries),
        metadataLastRetryAt: Value(DateTime.now()),
      ),
    );
  }

  /// Retires rows that already spent their retry budget under the old generic
  /// `failed` status (ENG-377), at startup.
  ///
  /// The writers no longer produce this shape, but that only helps recordings
  /// made after the update. Devices are carrying these rows now — that is what
  /// was reported — and each one keeps the pending counter high and the sync
  /// chip lit over a queue that refuses it. Without this sweep the person who
  /// reported the bug would install the fix and still see the bug.
  ///
  /// Runs on every launch, so it is written to be idempotent: the `failed`
  /// clause stops matching as soon as a row is retired. Deliberately a data
  /// normalisation here rather than a schema migration — nothing about the
  /// table changes, only rows the old code left behind.
  Future<int> normalizeExhaustedUploads() async {
    return (_db.update(_db.localRecordings)..where(
          (t) =>
              t.uploadStatus.equals('failed') &
              t.retryCount.isBiggerOrEqualValue(kMaxUploadRetries),
        ))
        .write(
          const LocalRecordingsCompanion(
            uploadStatus: Value('failed_exhausted'),
          ),
        );
  }

  Future<int> requeueUploadsWithLostStoryteller() async {
    final knownStorytellers = _db.selectOnly(_db.localStorytellers)
      ..addColumns([_db.localStorytellers.id]);
    return (_db.update(_db.localRecordings)..where(
          (t) =>
              t.uploadStatus.equals('failed_exhausted') &
              t.storytellerId
                  .substr(1, localStorytellerIdPrefix.length)
                  .equals(localStorytellerIdPrefix) &
              t.storytellerId.isNotInQuery(knownStorytellers),
        ))
        .write(_requeueCompanion);
  }

  /// Persists a freshly-downloaded audio file alongside its full metadata.
  /// If a row for [recording.id] already exists locally, only [localFilePath]
  /// and the server's review flags are updated, so local edits (description,
  /// storyteller, secondary classification) are preserved. Otherwise the full
  /// row is inserted from
  /// every entity field, so all metadata reaches the database — the
  /// hand-picked-subset bug from ENG-64 cannot recur here. The persistence-only
  /// columns (`lastRetryAt`, `md5Hash`) are left absent (null), which is correct
  /// for a server-sourced recording with no prior local row.
  Future<void> cacheDownloadedAudio({
    required LocalRecordingEntity recording,
    required String localFilePath,
  }) async {
    await _db.transaction(() async {
      final existing = await getRecordingById(recording.id);
      if (existing != null) {
        // The review flags ride along with the path even though the rest of the
        // server's metadata does not. The narrow update exists to protect local
        // *edits*; the flags are not an edit — only the server produces them,
        // and it recomputed them just before answering (ENG-373). Leaving them
        // stale here would mean a downloaded recording never learns what it
        // still owes (ENG-379).
        await (_db.update(
          _db.localRecordings,
        )..where((t) => t.id.equals(recording.id))).write(
          LocalRecordingsCompanion(
            localFilePath: Value(localFilePath),
            reviewFlagsJson: Value(encodeReviewFlags(recording.reviewFlags)),
            uploadedAt: Value.absentIfNull(recording.uploadedAt),
          ),
        );
      } else {
        await _db
            .into(_db.localRecordings)
            .insert(
              LocalRecordingsCompanion(
                id: Value(recording.id),
                projectId: Value(recording.projectId),
                genreId: Value(recording.genreId),
                subcategoryId: Value(recording.subcategoryId),
                title: Value(recording.title),
                description: Value(recording.description),
                durationSeconds: Value(recording.durationSeconds),
                fileSizeBytes: Value(recording.fileSizeBytes),
                format: Value(recording.format),
                localFilePath: Value(localFilePath),
                uploadStatus: Value(recording.uploadStatus),
                serverId: Value(recording.serverId),
                gcsUrl: Value(recording.gcsUrl),
                registerId: Value(recording.registerId),
                secondaryGenreId: Value(recording.secondaryGenreId),
                secondarySubcategoryId: Value(recording.secondarySubcategoryId),
                secondaryRegisterId: Value(recording.secondaryRegisterId),
                storytellerId: Value(recording.storytellerId),
                userId: Value(recording.userId),
                cleaningStatus: Value(recording.cleaningStatus),
                recordedAt: Value(recording.recordedAt),
                createdAt: Value(recording.createdAt),
                retryCount: Value(recording.retryCount),
                resumableSessionUri: Value(recording.resumableSessionUri),
                uploadedBytes: Value(recording.uploadedBytes),
                splitFromId: Value(recording.splitFromId),
                splitIndex: Value(recording.splitIndex),
                splitSegmentCount: Value(recording.splitSegmentCount),
                reviewFlagsJson: Value(
                  encodeReviewFlags(recording.reviewFlags),
                ),
                uploadedAt: Value(recording.uploadedAt),
              ),
            );
      }
    });
  }

  Future<bool> replaceAudio({
    required String recordingId,
    required String newFilePath,
    required double newDurationSeconds,
    required int newFileSizeBytes,
    String? newFormat,
  }) async {
    final rows =
        await (_db.update(
          _db.localRecordings,
        )..where((t) => t.id.equals(recordingId))).write(
          LocalRecordingsCompanion(
            localFilePath: Value(newFilePath),
            durationSeconds: Value(newDurationSeconds),
            fileSizeBytes: Value(newFileSizeBytes),
            format: Value.absentIfNull(newFormat),
            uploadStatus: const Value('local'),
            md5Hash: const Value(null),
            resumableSessionUri: const Value(null),
            uploadedBytes: const Value(0),
            retryCount: const Value(0),
            lastRetryAt: const Value(null),
          ),
        );
    return rows > 0;
  }

  /// [replaceAudio], plus the outbox entry that tells the server the audio it
  /// already holds has changed shape (ENG-402).
  ///
  /// One transaction, because the two halves are one intent: the row alone puts
  /// the new audio in the upload queue, and the upload is confirmed against the
  /// `duration_seconds`/`file_size_bytes` the server still holds — so a row
  /// re-queued without the owed facts uploads bytes the server then refuses.
  /// The drain runs ahead of the uploads in the same pass, which is what makes
  /// the pair arrive in that order.
  ///
  /// Nothing is owed when the server does not have the recording: there is
  /// nothing to correct, and a mark the outbox never selects (it requires a
  /// `serverId`) would leave the row wearing "edit not yet sent" forever.
  ///
  /// A recording the server has keeps its format whatever [newFormat] says:
  /// the server confirms the upload against the blob its stored format names.
  Future<bool> replaceAudioAndQueueResend({
    required String recordingId,
    required String newFilePath,
    required double newDurationSeconds,
    required int newFileSizeBytes,
    String? newFormat,
    required String? editedBy,
  }) async {
    return _db.transaction(() async {
      final row = await getRecordingById(recordingId);
      if (row == null) return false;
      final onServer = row.serverId != null && row.serverId!.isNotEmpty;
      await replaceAudio(
        recordingId: recordingId,
        newFilePath: newFilePath,
        newDurationSeconds: newDurationSeconds,
        newFileSizeBytes: newFileSizeBytes,
        newFormat: onServer ? null : newFormat,
      );
      if (onServer) {
        await markMetadataPending(recordingId, {
          PendingMetadataField.audio,
        }, editedBy: editedBy);
      }
      return true;
    });
  }

  /// Defense in depth: throws [SegmentClassificationCollisionException] when a
  /// child's effective primary triple would be identical to the secondary
  /// triple it inherits from [parent]. Só o trio inteiro colide (ENG-72):
  /// mesmo gênero com subcategoria diferente é um par legítimo.
  /// The server enforces `secondary != primary` and would reject the upload
  /// with a 422; the UI is expected to block this case before reaching here.
  void _assertNoSecondaryCollision(
    LocalRecordingEntity parent,
    List<SplitSegmentSpec> segments,
  ) {
    for (final seg in segments) {
      if (secondaryEqualsPrimary(
        primaryRegisterId: _effective(seg.registerOverride, parent.registerId),
        primaryGenreId: _effective(seg.genreOverride, parent.genreId),
        primarySubcategoryId: _subcategoryOf(seg, parent),
        secondaryRegisterId: parent.secondaryRegisterId,
        secondaryGenreId: parent.secondaryGenreId,
        secondarySubcategoryId: parent.secondarySubcategoryId,
      )) {
        throw SegmentClassificationCollisionException(seg.id);
      }
    }
  }

  static String? _effective(String? override, String? inherited) =>
      (override != null && override.isNotEmpty) ? override : inherited;

  static String? _subcategoryOf(
    SplitSegmentSpec segment,
    LocalRecordingEntity parent,
  ) => _effective(
    segment.subcategoryOverride,
    (segment.genreOverride ?? '').isEmpty ? parent.subcategoryId : null,
  );

  /// Atomically replaces [parent] with its split children: inserts one child
  /// row per segment and deletes the parent row in a single transaction, so a
  /// partial failure can never leave orphaned children alongside a surviving
  /// parent. See ENG-125.
  Future<List<String>> splitRecordingReplacingParent({
    required LocalRecordingEntity parent,
    required List<SplitSegmentSpec> segments,
    required String? owner,
  }) async {
    _assertNoSecondaryCollision(parent, segments);
    return _db.transaction(() async {
      final row = await getRecordingById(parent.id);
      final serverId = row?.serverId ?? parent.serverId ?? '';
      final origin = row == null || acceptedOnce(row) ? null : row.splitFromId;
      final originWaits = origin != null && await _isRemovalOwed(origin);
      final ids = await _insertSplitChildren(
        parent,
        segments,
        owner,
        originId: originWaits
            ? origin
            : (serverId.isEmpty ? parent.id : serverId),
      );
      await (_db.delete(
        _db.localRecordings,
      )..where((t) => t.id.equals(parent.id))).go();
      if (serverId.isNotEmpty && owner != null) {
        await _db
            .into(_db.owedRemovals)
            .insertOnConflictUpdate(
              OwedRemoval(serverId: serverId, userId: owner),
            );
      }
      return ids;
    });
  }

  Future<bool> _isRemovalOwed(String serverId) async => (await (_db.select(
    _db.owedRemovals,
  )..where((t) => t.serverId.equals(serverId))).get()).isNotEmpty;

  /// The removals of [userId] that wait for no part: none the phone still
  /// holds is off the server.
  Future<List<OwedRemoval>> removalsToAskOf(String userId) {
    final part = _db.localRecordings;
    return (_db.select(_db.owedRemovals)..where(
          (t) =>
              t.userId.equals(userId) &
              notExistsQuery(
                _db.select(part)..where(
                  (p) =>
                      p.splitFromId.equalsExp(t.serverId) &
                      p.uploadStatus.isNotIn(const ['uploaded', 'verified']),
                ),
              ),
        ))
        .get();
  }

  Stream<Set<String>> watchOwedOriginals(String? userId) {
    if (userId == null) return Stream.value(const {});
    return (_db.select(_db.owedRemovals)..where((t) => t.userId.equals(userId)))
        .watch()
        .map((owed) => {for (final o in owed) o.serverId});
  }

  Future<void> settleRemoval(OwedRemoval owed) =>
      _db.delete(_db.owedRemovals).delete(owed);

  Future<void> insertRecordingFromEdit({
    required LocalRecordingEntity parent,
    required SplitSegmentSpec recording,
  }) async {
    _assertNoSecondaryCollision(parent, [recording]);
    await _db.transaction(
      () => _insertSplitChildren(parent, [recording], parent.userId),
    );
  }

  /// Inserts one child row per segment, propagating parent metadata per the
  /// contract in `docs/recording-split-semantics.md`. Runs in the caller's
  /// transaction; does not open its own.
  Future<List<String>> _insertSplitChildren(
    LocalRecordingEntity parent,
    List<SplitSegmentSpec> segments,
    String? owner, {
    String? originId,
  }) async {
    final ids = <String>[];
    for (final (index, seg) in segments.indexed) {
      await _db
          .into(_db.localRecordings)
          .insert(
            LocalRecordingsCompanion(
              id: Value(seg.id),
              projectId: Value(parent.projectId),
              genreId: Value(
                (seg.genreOverride != null && seg.genreOverride!.isNotEmpty)
                    ? seg.genreOverride!
                    : parent.genreId,
              ),
              subcategoryId: Value(_subcategoryOf(seg, parent)),
              registerId:
                  (seg.registerOverride != null &&
                      seg.registerOverride!.isNotEmpty)
                  ? Value(seg.registerOverride)
                  : Value(parent.registerId),
              secondaryGenreId: Value(parent.secondaryGenreId),
              secondarySubcategoryId: Value(parent.secondarySubcategoryId),
              secondaryRegisterId: Value(parent.secondaryRegisterId),
              storytellerId: Value(parent.storytellerId),
              userId: Value(owner),
              title: Value(seg.title),
              description: Value(parent.description),
              durationSeconds: Value(seg.durationSeconds),
              fileSizeBytes: Value(seg.fileSizeBytes),
              format: Value(seg.format ?? parent.format),
              localFilePath: Value(seg.localFilePath),
              uploadStatus: const Value('local'),
              cleaningStatus: const Value('none'),
              recordedAt: Value(parent.recordedAt),
              splitFromId: Value(originId),
              splitIndex: Value(originId == null ? null : index),
              splitSegmentCount: Value(
                originId == null ? null : segments.length,
              ),
            ),
          );
      ids.add(seg.id);
    }
    return ids;
  }

  Future<bool> renameAutomaticTitle(String id, String title) async {
    final renamed =
        await (_db.update(_db.localRecordings)
              ..where((t) => t.id.equals(id) & t.automaticTitle.isNotNull()))
            .write(LocalRecordingsCompanion(title: Value(title)));
    return renamed > 0;
  }

  /// Spends one retry, and retires the row when that was the last one.
  ///
  /// The ceiling is decided here rather than by the caller because this is
  /// where the count is read: an attempt that failed before it could read the
  /// row would otherwise start counting from zero and leave the row at `failed`
  /// with a spent budget — queued by [getPendingUploadsOf], refused by the drain,
  /// forever (ENG-377). `failed` therefore always means a retry is still
  /// coming, whatever threw and wherever.
  Future<bool> markAsFailed(
    String id, {
    UploadStopCause cause = UploadStopCause.other,
  }) async {
    final recording = await getRecordingById(id);
    if (recording == null) return false;

    final spent = recording.retryCount + 1;
    final rows =
        await (_db.update(
          _db.localRecordings,
        )..where((t) => t.id.equals(id))).write(
          LocalRecordingsCompanion(
            uploadStatus: Value(
              spent >= kMaxUploadRetries ? 'failed_exhausted' : 'failed',
            ),
            retryCount: Value(spent),
            lastRetryAt: Value(DateTime.now()),
            uploadStopCause: Value(cause.stored),
          ),
        );
    return rows > 0;
  }

  LocalRecordingEntity _fromRow(LocalRecording row) =>
      localRecordingToEntity(row);
}

/// Per-segment input for [LocalRecordingRepository.splitRecordingReplacingParent].
/// Fields that vary per child; the rest are inherited from the parent.
class SplitSegmentSpec {
  final String id;
  final String title;
  final String localFilePath;
  final double durationSeconds;
  final int fileSizeBytes;
  final String? genreOverride;
  final String? subcategoryOverride;
  final String? registerOverride;
  final String? format;

  const SplitSegmentSpec({
    required this.id,
    required this.title,
    required this.localFilePath,
    required this.durationSeconds,
    required this.fileSizeBytes,
    this.genreOverride,
    this.subcategoryOverride,
    this.registerOverride,
    this.format,
  });
}

Set<PendingMetadataField> _editedBetween(
  LocalRecording sent,
  LocalRecording now,
) => {
  if (now.title != sent.title) PendingMetadataField.title,
  if (now.description != sent.description) PendingMetadataField.description,
  if (now.genreId != sent.genreId) PendingMetadataField.genre,
  if (now.subcategoryId != sent.subcategoryId) PendingMetadataField.subcategory,
  if (now.registerId != sent.registerId) PendingMetadataField.register,
  if (now.secondaryGenreId != sent.secondaryGenreId ||
      now.secondarySubcategoryId != sent.secondarySubcategoryId ||
      now.secondaryRegisterId != sent.secondaryRegisterId)
    PendingMetadataField.secondary,
  if (now.storytellerId != sent.storytellerId) PendingMetadataField.storyteller,
  if ((now.durationSeconds, now.fileSizeBytes) !=
      (sent.durationSeconds, sent.fileSizeBytes))
    PendingMetadataField.audio,
};
