import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../../core/database/app_database.dart';
import '../services/segment_paths.dart';

bool isContinued(RecordingSession session) {
  final anchor = session.finalizedAudioPath;
  if (anchor == null) return false;
  final segments = jsonDecode(session.segmentPathsJson);
  return segments is List &&
      segments.isNotEmpty &&
      p.basename('${segments.first}') == p.basename(anchor);
}

class RecordingSessionRepository {
  final AppDatabase _db;

  RecordingSessionRepository(this._db);

  Future<void> insertSession(RecordingSessionsCompanion data) async {
    await _db.into(_db.recordingSessions).insert(data);
  }

  Future<RecordingSession?> getById(String id) {
    return (_db.select(
      _db.recordingSessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<RecordingSession>> findActiveSessions() {
    return (_db.select(
      _db.recordingSessions,
    )..where((t) => t.status.equals('active'))).get();
  }

  Future<List<RecordingSession>> findCrashedSessions(
    String userId, {
    String? activeProjectId,
  }) {
    final audio = _db.recordingSessions.finalizedAudioPath;
    final stopped = _db.selectOnly(_db.localRecordings)
      ..addColumns([_db.localRecordings.localFilePath])
      ..where(
        _db.localRecordings.uploadStatus.equals('web_uploading') &
            _db.localRecordings.userId.equals(userId) &
            _db.localRecordings.projectId.equals(activeProjectId ?? ''),
      );
    return (_db.select(_db.recordingSessions)
          ..where(
            (t) =>
                t.status.equals('crashed') &
                t.userId.equals(userId) &
                (audio.isNull() | audio.isNotInQuery(stopped)),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  Future<List<RecordingSession>> findKeptByAudio(String audioKey) {
    return (_db.select(_db.recordingSessions)..where(
          (t) =>
              t.status.equals('crashed') &
              t.finalizedAudioPath.equals(audioKey),
        ))
        .get();
  }

  /// Sessions that reached the end of a recording and may still owe the user
  /// something: stopped normally, or ended by being recovered. Both can hold
  /// finalized audio that was never saved (ENG-420).
  Future<List<RecordingSession>> findFinishedSessions() {
    return (_db.select(_db.recordingSessions)
          ..where((t) => t.status.isIn(const ['completed', 'recovered']))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  /// Sessions parked in the terminal `discarded` status.
  ///
  /// Nothing deletes session rows, so a row that reached this status while its
  /// audio was still on disk is still here — with its path, its segments and
  /// its metadata. That is what makes the one-shot recovery of the ENG-521 era
  /// a query rather than a directory scan (ENG-522).
  Future<List<RecordingSession>> findDiscardedSessions() {
    return (_db.select(_db.recordingSessions)
          ..where((t) => t.status.equals('discarded'))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  /// Onde cada sessão que ainda pode devolver algo guardou o áudio dela.
  ///
  /// No aparelho isso é um caminho de arquivo; no navegador é a chave do
  /// armazenamento, e é o que impede a faxina do ENG-426 de recolher em 24
  /// horas os bytes de uma gravação que acabou de ser registrada (ENG-519).
  /// `discarded` é a única resposta final — uma sessão nesse estado não é
  /// oferecida por consulta nenhuma, então o áudio dela volta a ser coletável.
  ///
  /// Uma consulta por varredura, não uma por chave.
  Future<Set<String>> getLiveAudioAnchors() async {
    final anchor = _db.recordingSessions.finalizedAudioPath;
    final rows =
        await (_db.selectOnly(_db.recordingSessions)
              ..addColumns([anchor])
              ..where(
                anchor.isNotNull() &
                    _db.recordingSessions.status.isNotValue('discarded'),
              ))
            .get();
    return rows.map((row) => row.read(anchor)).whereType<String>().toSet();
  }

  Future<void> markActive(String sessionId) async {
    await _setStatus(sessionId, 'active');
  }

  Future<void> appendSegment(
    String sessionId,
    String path,
    double segmentDurationSeconds,
  ) async {
    final session = await getById(sessionId);
    if (session == null) return;

    final paths = _decodeSegments(session.segmentPathsJson);
    paths.add(path);

    await (_db.update(
      _db.recordingSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      RecordingSessionsCompanion(
        segmentPathsJson: Value(jsonEncode(paths)),
        totalDurationSeconds: Value(
          session.totalDurationSeconds + segmentDurationSeconds,
        ),
        lastCheckpointAt: Value(DateTime.now()),
        lastSegmentIndex: session.finalizedAudioPath == null
            ? Value(session.lastSegmentIndex + 1)
            : const Value.absent(),
      ),
    );
  }

  Future<void> setPaused(String sessionId, bool paused) async {
    await (_db.update(_db.recordingSessions)
          ..where((t) => t.id.equals(sessionId)))
        .write(RecordingSessionsCompanion(isPaused: Value(paused)));
  }

  /// Anchors the session to the audio it produced, then marks it completed
  /// (ENG-420).
  ///
  /// The two writes live together because the order between them is the whole
  /// point: a `completed` row must never exist without a pointer to its
  /// artifact. Dying between them leaves the session anchored but not
  /// completed, which is the harmless direction.
  Future<void> completeWithFinalizedAudio(
    String sessionId, {
    required String filePath,
    required double durationSeconds,
    List<String> joined = const [],
  }) async {
    await _anchorThen(
      sessionId,
      filePath,
      durationSeconds,
      'completed',
      joined,
    );
  }

  /// The same, for a session that ends by being recovered rather than stopped
  /// normally — resuming an interrupted recording and stopping it, or the user
  /// confirming a recovery. Both produce real finalized audio, so both owe the
  /// row a pointer; without it the sweep cannot tell them from a session that
  /// never finalized at all.
  Future<void> recoverWithFinalizedAudio(
    String sessionId, {
    required String filePath,
    required double durationSeconds,
    List<String> joined = const [],
  }) async {
    await _anchorThen(
      sessionId,
      filePath,
      durationSeconds,
      'recovered',
      joined,
    );
  }

  Future<void> _anchorThen(
    String sessionId,
    String filePath,
    double durationSeconds,
    String status,
    List<String> joined,
  ) async {
    final session = await getById(sessionId);
    await (_db.update(
      _db.recordingSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      RecordingSessionsCompanion(
        finalizedAudioPath: Value(filePath),
        finalizedDurationSeconds: Value(durationSeconds),
        lastSegmentIndex: session == null
            ? const Value.absent()
            : Value(_joinedUpTo(session, joined)),
      ),
    );
    await _setStatus(sessionId, status);
  }

  Future<void> markCompleted(String sessionId) async {
    await _setStatus(sessionId, 'completed');
  }

  Future<void> markCrashed(String sessionId) async {
    await _setStatus(sessionId, 'crashed');
  }

  Future<void> markRecovered(String sessionId) async {
    await _setStatus(sessionId, 'recovered');
  }

  Future<void> markDiscarded(String sessionId) async {
    await _setStatus(sessionId, 'discarded');
  }

  Future<void> restoreStatus(String sessionId, String status) async {
    await _setStatus(sessionId, status);
  }

  Future<void> restore(RecordingSession session) async {
    await _db.update(_db.recordingSessions).replace(session);
  }

  Future<void> keepJoined(
    String sessionId, {
    required String filePath,
    required double durationSeconds,
  }) async {
    final session = await getById(sessionId);
    if (session == null) return;
    await (_db.update(
      _db.recordingSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      RecordingSessionsCompanion(
        finalizedAudioPath: Value(filePath),
        finalizedDurationSeconds: Value(durationSeconds),
        segmentPathsJson: const Value('[]'),
        totalDurationSeconds: Value(durationSeconds),
        lastSegmentIndex: Value(_joinedUpTo(session, const [])),
      ),
    );
  }

  Future<void> continueFrom(
    String sessionId,
    List<String> segmentPaths,
    double durationSeconds,
  ) async {
    final session = await getById(sessionId);
    await (_db.update(
      _db.recordingSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      RecordingSessionsCompanion(
        segmentPathsJson: Value(jsonEncode(segmentPaths)),
        totalDurationSeconds: Value(durationSeconds),
        lastSegmentIndex: Value(
          max(session?.lastSegmentIndex ?? -1, segmentPaths.length - 1),
        ),
      ),
    );
  }

  int _joinedUpTo(RecordingSession session, List<String> joined) => [
    session.lastSegmentIndex,
    for (final path in [
      ..._decodeSegments(session.segmentPathsJson),
      ...joined,
    ])
      SegmentPaths.indexInName(path, session.id) ?? -1,
  ].reduce(max);

  Future<void> _setStatus(String sessionId, String status) async {
    await (_db.update(_db.recordingSessions)
          ..where((t) => t.id.equals(sessionId)))
        .write(RecordingSessionsCompanion(status: Value(status)));
  }

  Future<void> claimUnowned(String userId) async {
    await (_db.update(_db.recordingSessions)..where((t) => t.userId.isNull()))
        .write(RecordingSessionsCompanion(userId: Value(userId)));
  }

  Future<void> deleteSession(String sessionId) async {
    await (_db.delete(
      _db.recordingSessions,
    )..where((t) => t.id.equals(sessionId))).go();
  }

  List<String> decodeSegmentPaths(RecordingSession session) {
    return _decodeSegments(session.segmentPathsJson);
  }

  List<String> _decodeSegments(String json) {
    if (json.isEmpty) return <String>[];
    final decoded = jsonDecode(json);
    if (decoded is! List) return <String>[];
    return decoded.whereType<String>().toList();
  }
}
