import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/storyteller.dart';

const _pendingStatuses = ['local', 'failed', 'uploading'];

/// A storyteller sent from this phone whose place in the list the server's own
/// row has taken. The row stays because a draft, an open screen or a save in
/// progress may still name its temporary id, and only this row says who that is.
const replacedStorytellerStatus = 'replaced';

class LocalStorytellerRepository {
  final AppDatabase _db;

  LocalStorytellerRepository(this._db);

  Future<void> upsertAll(List<Storyteller> items, String projectId) async {
    final synced =
        await (_db.select(_db.localStorytellers)..where(
              (tbl) =>
                  tbl.projectId.equals(projectId) &
                  tbl.syncStatus.isNotIn(_pendingStatuses) &
                  tbl.serverId.isNotNull(),
            ))
            .get();
    await _db.batch((batch) {
      for (final row in synced) {
        batch.update(
          _db.localRecordings,
          LocalRecordingsCompanion(storytellerId: Value(row.serverId)),
          where: (tbl) => tbl.storytellerId.equals(row.id),
        );
      }
      batch.update(
        _db.localStorytellers,
        const LocalStorytellersCompanion(
          syncStatus: Value(replacedStorytellerStatus),
        ),
        where: (tbl) =>
            tbl.projectId.equals(projectId) &
            tbl.syncStatus.isNotIn(_pendingStatuses) &
            tbl.serverId.isNotNull(),
      );
      batch.deleteWhere(
        _db.localStorytellers,
        (tbl) =>
            tbl.projectId.equals(projectId) &
            tbl.syncStatus.isNotIn(_pendingStatuses) &
            tbl.serverId.isNull(),
      );
      batch.insertAll(
        _db.localStorytellers,
        items.map(_toCompanion).toList(),
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<Storyteller>> getByProject(
    String projectId,
    String? userId,
  ) async {
    final rows =
        await (_db.select(_db.localStorytellers)
              ..where((tbl) => _visibleTo(tbl, projectId, userId))
              ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
            .get();
    return rows.map(_fromRow).toList();
  }

  Future<Map<String, String>> namesByProject(
    String projectId,
    String? userId,
  ) async {
    final rows =
        await (_db.select(_db.localStorytellers)..where(
              (tbl) =>
                  _visibleTo(tbl, projectId, userId) |
                  tbl.projectId.equals(projectId) &
                      tbl.syncStatus.equals(replacedStorytellerStatus),
            ))
            .get();
    final names = {
      for (final row in rows)
        if (row.syncStatus != replacedStorytellerStatus) ...{
          row.id: row.name,
          if (row.serverId case final serverId?) serverId: row.name,
        },
    };
    return {
      for (final row in rows) row.id: names[row.serverId] ?? row.name,
      ...names,
    };
  }

  Expression<bool> _visibleTo(
    $LocalStorytellersTable tbl,
    String projectId,
    String? userId,
  ) {
    final sent = tbl.syncStatus.isNotIn(_pendingStatuses);
    return tbl.projectId.equals(projectId) &
        tbl.syncStatus.equals(replacedStorytellerStatus).not() &
        (userId == null ? sent : sent | tbl.createdByUserId.equals(userId));
  }

  Future<Storyteller?> getById(String id) async {
    final row = await getRowById(id);
    if (row == null) return null;
    final serverId = row.serverId;
    final current =
        row.syncStatus == replacedStorytellerStatus && serverId != null
        ? await getRowById(serverId)
        : null;
    return _fromRow(current ?? row);
  }

  Future<LocalStoryteller?> getRowById(String id) async {
    return (_db.select(
      _db.localStorytellers,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<String?> sendableId(String id) async {
    final row = await getRowById(id);
    if (row == null) return id.startsWith(localStorytellerIdPrefix) ? null : id;
    final sentAs = row.serverId;
    if (sentAs != null && sentAs.isNotEmpty) return sentAs;
    return row.syncStatus == 'synced' ? id : null;
  }

  Future<void> delete(String id) async {
    await (_db.delete(
      _db.localStorytellers,
    )..where((tbl) => tbl.id.equals(id) | tbl.serverId.equals(id))).go();
  }

  Future<void> markReplaced(String id) async {
    await (_db.update(
      _db.localStorytellers,
    )..where((tbl) => tbl.id.equals(id))).write(
      const LocalStorytellersCompanion(
        syncStatus: Value(replacedStorytellerStatus),
      ),
    );
  }

  Future<bool> deleteUnsent(String id) async {
    final rows =
        await (_db.delete(_db.localStorytellers)..where(
              (tbl) =>
                  tbl.id.equals(id) & tbl.syncStatus.isIn(['local', 'failed']),
            ))
            .go();
    return rows > 0;
  }

  Future<bool> updateUnsent(
    String id, {
    String? name,
    StorytellerSex? sex,
    int? age,
    bool clearAge = false,
    String? location,
    String? dialect,
  }) async {
    final rows =
        await (_db.update(_db.localStorytellers)..where(
              (tbl) =>
                  tbl.id.equals(id) & tbl.syncStatus.isIn(['local', 'failed']),
            ))
            .write(
              LocalStorytellersCompanion(
                name: Value.absentIfNull(name),
                sex: Value.absentIfNull(sex?.toWire()),
                age: clearAge ? const Value(null) : Value.absentIfNull(age),
                location: Value.absentIfNull(location),
                dialect: Value.absentIfNull(dialect),
              ),
            );
    return rows > 0;
  }

  Future<void> resetStuckUploading() async {
    await (_db.update(_db.localStorytellers)
          ..where((tbl) => tbl.syncStatus.equals('uploading')))
        .write(const LocalStorytellersCompanion(syncStatus: Value('local')));
  }

  Future<void> insertLocal(
    Storyteller storyteller, {
    String syncStatus = 'local',
  }) async {
    await _db
        .into(_db.localStorytellers)
        .insert(
          _toCompanion(storyteller).copyWith(syncStatus: Value(syncStatus)),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> claimUnowned(String userId) async {
    await (_db.update(_db.localStorytellers)..where(
          (tbl) =>
              tbl.createdByUserId.isNull() &
              tbl.syncStatus.isIn(_pendingStatuses),
        ))
        .write(LocalStorytellersCompanion(createdByUserId: Value(userId)));
  }

  Future<List<LocalStoryteller>> getPendingSyncs() async {
    return (_db.select(
      _db.localStorytellers,
    )..where((tbl) => tbl.syncStatus.isIn(_pendingStatuses))).get();
  }

  Future<bool> markUploading(String id) async {
    final rows =
        await (_db.update(
          _db.localStorytellers,
        )..where((tbl) => tbl.id.equals(id) & tbl.serverId.isNull())).write(
          const LocalStorytellersCompanion(syncStatus: Value('uploading')),
        );
    return rows > 0;
  }

  Future<void> putBack(LocalStoryteller row) async {
    await (_db.update(_db.localStorytellers)
          ..where((tbl) => tbl.id.equals(row.id)))
        .write(LocalStorytellersCompanion(syncStatus: Value(row.syncStatus)));
  }

  Future<void> markUploaded(String localId, String serverId) async {
    await (_db.update(
      _db.localStorytellers,
    )..where((tbl) => tbl.id.equals(localId))).write(
      LocalStorytellersCompanion(
        serverId: Value(serverId),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> markFailed(String id) async {
    final row = await getRowById(id);
    if (row == null) return;
    await (_db.update(
      _db.localStorytellers,
    )..where((tbl) => tbl.id.equals(id))).write(
      LocalStorytellersCompanion(
        syncStatus: const Value('failed'),
        retryCount: Value(row.retryCount + 1),
        lastRetryAt: Value(DateTime.now()),
      ),
    );
  }

  LocalStorytellersCompanion _toCompanion(Storyteller s) {
    return LocalStorytellersCompanion(
      id: Value(s.id),
      projectId: Value(s.projectId),
      name: Value(s.name),
      sex: Value(s.sex.toWire()),
      age: Value(s.age),
      location: Value(s.location),
      dialect: Value(s.dialect),
      externalAcceptanceConfirmed: Value(s.externalAcceptanceConfirmed),
      createdAt: Value(s.createdAt),
      updatedAt: Value(s.updatedAt),
      createdByUserId: Value(s.createdByUserId),
    );
  }

  Storyteller _fromRow(LocalStoryteller row) {
    return Storyteller(
      id: row.id,
      projectId: row.projectId,
      name: row.name,
      sex: StorytellerSex.fromWire(row.sex),
      age: row.age,
      location: row.location,
      dialect: row.dialect,
      externalAcceptanceConfirmed: row.externalAcceptanceConfirmed,
      createdByUserId: row.createdByUserId,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
