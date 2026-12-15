import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/config/upload_retry_policy.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/data/services/unowned_pending_claim.dart';
import 'package:oral_collector/features/sync/domain/repositories/connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockConnectivity extends Mock implements ConnectivityService {}

User _user(String id) =>
    User(id: id, email: '$id@example.com', isPlatformAdmin: false);

typedef _Owners = Map<String, String?>;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late AppDatabase db;
  late _MockAuthRepository authRepo;
  late _MockConnectivity connectivity;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    authRepo = _MockAuthRepository();
    connectivity = _MockConnectivity();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
  });

  void deviceSignedInAs(String? userId) {
    FlutterSecureStorage.setMockInitialValues({
      if (userId != null) ...{
        'access_token': 'token-$userId',
        'cached_user': jsonEncode(_user(userId).toJson()),
      },
    });
  }

  Future<void> addRecording(
    String id, {
    String? userId,
    String uploadStatus = 'local',
    String? serverId,
    String metadataSyncStatus = 'synced',
    String? editedBy,
  }) => db
      .into(db.localRecordings)
      .insert(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          localFilePath: '/audio/$id.m4a',
          recordedAt: DateTime(2026, 11, 30),
          userId: Value(userId),
          uploadStatus: Value(uploadStatus),
          serverId: Value(serverId),
          metadataSyncStatus: Value(metadataSyncStatus),
          metadataEditedByUserId: Value(editedBy),
        ),
      );

  Future<void> addSession(String id, {String? userId}) => db
      .into(db.recordingSessions)
      .insert(
        RecordingSessionsCompanion.insert(
          id: id,
          projectId: 'p1',
          genreId: 'g1',
          startedAt: DateTime(2026, 11, 30),
          userId: Value(userId),
        ),
      );

  Future<void> addStoryteller(
    String id, {
    String? createdBy,
    String syncStatus = 'local',
  }) => db
      .into(db.localStorytellers)
      .insert(
        LocalStorytellersCompanion.insert(
          id: id,
          projectId: 'p1',
          name: id,
          sex: 'female',
          syncStatus: Value(syncStatus),
          createdByUserId: Value(createdBy),
        ),
      );

  Future<void> seedDevice() async {
    await addRecording('rec-not-uploaded');
    await addRecording('rec-failed', uploadStatus: 'failed_exhausted');
    await addRecording('rec-not-uploaded-by-a', userId: 'A');
    await addRecording('rec-uploaded', uploadStatus: 'uploaded', serverId: '1');
    await addRecording('rec-verified', uploadStatus: 'verified', serverId: '2');
    await addRecording('rec-stopped', uploadStatus: 'failed', serverId: '5');
    await addRecording('rec-audio-replaced', serverId: '6');
    await addRecording('rec-details-not-sent', metadataSyncStatus: 'pending');
    await addRecording(
      'edit-pending',
      userId: 'A',
      uploadStatus: 'uploaded',
      serverId: 'srv-3',
      metadataSyncStatus: 'pending',
    );
    await addRecording(
      'edit-pending-by-a',
      userId: 'A',
      uploadStatus: 'uploaded',
      serverId: 'srv-4',
      metadataSyncStatus: 'pending',
      editedBy: 'A',
    );
    await addSession('session');
    await addSession('session-by-a', userId: 'A');
    await addStoryteller('storyteller-not-sent');
    await addStoryteller('storyteller-not-sent-by-a', createdBy: 'A');
    await addStoryteller('storyteller-synced', syncStatus: 'synced');
  }

  Future<_Owners> owners() async => {
    for (final r in await db.select(db.localRecordings).get()) ...{
      r.id: r.userId,
      '${r.id} edit': ?r.metadataEditedByUserId,
    },
    for (final s in await db.select(db.recordingSessions).get()) s.id: s.userId,
    for (final s in await db.select(db.localStorytellers).get())
      s.id: s.createdByUserId,
  };

  _Owners givenTo(String userId) => {
    'rec-not-uploaded': userId,
    'rec-failed': userId,
    'rec-not-uploaded-by-a': 'A',
    'rec-uploaded': null,
    'rec-verified': null,
    'rec-stopped': userId,
    'rec-audio-replaced': userId,
    'rec-details-not-sent': userId,
    'edit-pending': 'A',
    'edit-pending edit': userId,
    'edit-pending-by-a': 'A',
    'edit-pending-by-a edit': 'A',
    'session': userId,
    'session-by-a': 'A',
    'storyteller-not-sent': userId,
    'storyteller-not-sent-by-a': 'A',
    'storyteller-synced': null,
  };

  Future<ProviderContainer> openApp() async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        authRepositoryProvider.overrideWithValue(authRepo),
        connectivityServiceProvider.overrideWithValue(connectivity),
        databaseFileExistsProvider.overrideWithValue(() async => true),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authNotifierProvider.notifier).restoreSession();
    container.listen(unownedPendingClaimProvider, (_, _) {});
    await container.read(unownedPendingClaimProvider.future);
    return container;
  }

  Future<void> signIn(ProviderContainer container, String userId) async {
    when(() => authRepo.login('$userId@example.com', 'pw')).thenAnswer(
      (_) async => (
        user: _user(userId),
        accessToken: 'token-$userId',
        refreshToken: 'refresh-$userId',
      ),
    );
    await container
        .read(authNotifierProvider.notifier)
        .login('$userId@example.com', 'pw');
    await container.read(unownedPendingClaimProvider.future);
  }

  test('the app opening with B signed in gives B every pending item with no '
      'owner, and leaves owned and server-held items alone', () async {
    await seedDevice();
    deviceSignedInAs('B');

    await openApp();

    expect(await owners(), givenTo('B'));
  });

  test('the app opening with nobody signed in changes no row; B signing in '
      'afterwards gives B every pending item with no owner', () async {
    await seedDevice();
    final before = await owners();
    deviceSignedInAs(null);

    final container = await openApp();
    expect(await owners(), before);

    await signIn(container, 'B');
    expect(await owners(), givenTo('B'));
  });

  test('C signing in after B was given the items leaves them B\'s and takes '
      'only what has no owner', () async {
    await seedDevice();
    deviceSignedInAs('B');
    final container = await openApp();
    await addRecording('rec-left-later');

    await signIn(container, 'C');

    expect(await owners(), {...givenTo('B'), 'rec-left-later': 'C'});
  });

  Future<void> parkAll() => db
      .update(db.localRecordings)
      .write(
        const LocalRecordingsCompanion(
          uploadStatus: Value('failed_exhausted'),
          retryCount: Value(kMaxUploadRetries),
        ),
      );

  Future<(String, int)> parked() async {
    final row = await db.select(db.localRecordings).getSingle();
    return (row.uploadStatus, row.retryCount);
  }

  test('the app opening with A signed in hands A\'s final failure back to '
      'the queue with its whole retry budget', () async {
    await addRecording('rec-parked', userId: 'A');
    await parkAll();
    deviceSignedInAs('A');

    await openApp();

    expect(await parked(), ('local', 0));
  });

  test('an auth change that keeps A signed in leaves A\'s final failure '
      'parked', () async {
    await addRecording('rec-parked', userId: 'A');
    deviceSignedInAs('A');
    final container = await openApp();
    await parkAll();
    when(() => authRepo.getMe(any())).thenAnswer((_) async => _user('A'));

    await container
        .read(authNotifierProvider.notifier)
        .refreshSessionIfOnline();
    await container.read(unownedPendingClaimProvider.future);

    expect(await parked(), ('failed_exhausted', kMaxUploadRetries));
  });

  test('A signing out and in again hands A\'s final failure back to the '
      'queue with its whole retry budget', () async {
    await addRecording('rec-parked', userId: 'A');
    deviceSignedInAs('A');
    final container = await openApp();
    await (db.update(db.localRecordings)).write(
      const LocalRecordingsCompanion(
        uploadStatus: Value('failed_exhausted'),
        retryCount: Value(kMaxUploadRetries),
      ),
    );
    when(() => authRepo.logout(any())).thenAnswer((_) async {});

    await container.read(authNotifierProvider.notifier).logout();
    await signIn(container, 'A');

    final row = await db.select(db.localRecordings).getSingle();
    expect((row.uploadStatus, row.retryCount), ('local', 0));
  });
}
