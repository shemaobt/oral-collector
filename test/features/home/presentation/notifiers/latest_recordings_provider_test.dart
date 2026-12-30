import 'dart:async' show Completer;
import 'dart:io' show SocketException;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/home/presentation/notifiers/latest_recordings_provider.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/domain/entities/pending_metadata_field.dart';
import 'package:oral_collector/features/recording/domain/entities/recording_filter.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

import '../../../../support/signed_in.dart';

class _SwitchableProject extends ProjectNotifier {
  @override
  ProjectState build() => _stateFor('proj-1');

  void switchTo(String id) => state = _stateFor(id);

  static ProjectState _stateFor(String id) => ProjectState(
    activeProject: Project(id: id, name: id, languageId: 'pt'),
  );
}

class _QuietSync extends SyncNotifier {
  _QuietSync(this._online);

  final bool _online;

  @override
  SyncState build() => SyncState(isOnline: _online);

  void synced() => state = state.copyWith(lastSyncAt: DateTime.now());
}

class _ServerPages implements RecordingApiRepository {
  final pages = <String, Completer<List<ServerRecording>>>{};

  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) => pages.putIfAbsent(projectId, Completer.new).future;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

ServerRecording _onServer(
  String id,
  int day, {
  String? teller,
  String? tellerId,
}) => ServerRecording(
  id: id,
  projectId: 'proj-1',
  genreId: 'genre-1',
  registerId: 'register-1',
  storytellerId: tellerId,
  storytellerName: teller,
  durationSeconds: 60,
  fileSizeBytes: 1,
  format: 'm4a',
  uploadStatus: 'verified',
  cleaningStatus: 'none',
  recordedAt: DateTime(2026, 5, day),
);

void main() {
  late AppDatabase db;
  late _ServerPages server;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    server = _ServerPages();
  });

  tearDown(() => db.close());

  Future<void> onDevice(
    String id,
    int day, {
    String projectId = 'proj-1',
    String? serverId,
    String? tellerId,
    String? status,
    String owner = 'A',
    String metadataStatus = MetadataSyncStatus.synced,
    String? owedJson,
  }) => LocalRecordingRepository(db).insertRecording(
    LocalRecordingsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      genreId: const Value('genre-1'),
      localFilePath: Value('/tmp/$id.m4a'),
      uploadStatus: Value(status ?? (serverId == null ? 'local' : 'uploaded')),
      serverId: Value(serverId),
      userId: Value(owner),
      metadataSyncStatus: Value(metadataStatus),
      pendingMetadataJson: Value(owedJson ?? '[]'),
      storytellerId: Value(tellerId),
      recordedAt: Value(DateTime(2026, 5, day)),
    ),
  );

  Future<void> teller(String id, String name, {String? serverId}) => db
      .into(db.localStorytellers)
      .insert(
        LocalStorytellersCompanion.insert(
          id: id,
          projectId: 'proj-1',
          name: name,
          sex: 'female',
          serverId: Value(serverId),
        ),
      );

  ProviderContainer makeContainer({bool online = true}) {
    final container = ProviderContainer(
      overrides: [
        localRecordingRepositoryProvider.overrideWithValue(
          LocalRecordingRepository(db),
        ),
        localStorytellerRepositoryProvider.overrideWithValue(
          LocalStorytellerRepository(db),
        ),
        recordingApiRepositoryProvider.overrideWithValue(server),
        projectNotifierProvider.overrideWith(_SwitchableProject.new),
        syncNotifierProvider.overrideWith(() => _QuietSync(online)),
        signedInAs('A'),
      ],
    );
    container.listen(latestRecordingsProvider, (_, _) {});
    addTearDown(container.dispose);
    return container;
  }

  void answer(String projectId, List<ServerRecording> page) =>
      server.pages.putIfAbsent(projectId, Completer.new).complete(page);

  void refresh(ProviderContainer container) {
    server.pages.clear();
    (container.read(syncNotifierProvider.notifier) as _QuietSync).synced();
  }

  Future<List<(String, String?)>> settled(ProviderContainer container) async {
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return [
      for (final r in container.read(latestRecordingsProvider).requireValue)
        (r.recording.id, r.storytellerName),
    ];
  }

  test('holds no recording of another person that was not sent', () async {
    await onDevice('mine', 2);
    await onDevice('theirs', 3, owner: 'B');
    await onDevice(
      'theirs-begun',
      4,
      serverId: 's-b',
      status: 'failed',
      owner: 'B',
    );
    await onDevice('theirs-sent', 1, serverId: 's-theirs', owner: 'B');

    final ids = (await settled(makeContainer(online: false))).map((r) => r.$1);

    expect(ids, ['mine', 'theirs-sent']);
  });

  group('últimas gravações', () {
    setUp(() async {
      await onDevice('sent', 5, serverId: 's-sent', tellerId: 'st-iraci');
      await onDevice('device-a', 4, tellerId: 'st-teresa');
      await onDevice('device-b', 3);
      await teller('st-iraci', 'Dona Iraci');
      await teller('st-teresa', 'Dona Teresa');
    });

    test('holds the five newest, newest first, each once', () async {
      final container = makeContainer();
      answer('proj-1', [
        _onServer('s-new', 6, teller: 'Seu Joaquim'),
        _onServer('s-sent', 5, teller: 'Dona Iraci'),
        _onServer('s-old', 2),
        _onServer('s-oldest', 1),
      ]);

      expect(await settled(container), [
        ('s-new', 'Seu Joaquim'),
        ('s-sent', 'Dona Iraci'),
        ('device-a', 'Dona Teresa'),
        ('device-b', null),
        ('s-old', null),
      ]);
    });

    test('a divided original waiting to be removed gives way to its '
        'part', () async {
      final rows = LocalRecordingRepository(db);
      await rows.splitRecordingReplacingParent(
        parent: (await rows.getRecordingEntityById('sent'))!,
        segments: const [
          SplitSegmentSpec(
            id: 'part',
            title: 'part',
            localFilePath: '/tmp/part.m4a',
            durationSeconds: 5,
            fileSizeBytes: 8,
          ),
        ],
        owner: 'A',
      );
      final container = makeContainer();
      answer('proj-1', [_onServer('s-sent', 5), _onServer('s-old', 2)]);

      expect(
        [for (final (id, _) in await settled(container)) id],
        ['part', 'device-a', 'device-b', 's-old'],
      );
    });

    test('with no internet holds the device\'s, with its names', () async {
      final container = makeContainer(online: false);

      expect(await settled(container), [
        ('sent', 'Dona Iraci'),
        ('device-a', 'Dona Teresa'),
        ('device-b', null),
      ]);
    });

    test(
      'after a change of project holds none of the previous one\'s',
      () async {
        await onDevice('other-device', 2, projectId: 'proj-2');
        final container = makeContainer();
        answer('proj-1', [_onServer('s-new', 6)]);
        final previous = [for (final (id, _) in await settled(container)) id];

        (container.read(projectNotifierProvider.notifier) as _SwitchableProject)
            .switchTo('proj-2');
        final before = container.read(latestRecordingsProvider).valueOrNull;
        expect([
          for (final r in before ?? const <LatestRecording>[]) r.recording.id,
        ], everyElement(isNot(isIn(previous))));

        answer('proj-2', [_onServer('other-server', 7)]);
        expect(
          [for (final (id, _) in await settled(container)) id],
          ['other-server', 'other-device'],
        );
      },
    );
    test('shows the device\'s before the server answers', () async {
      final container = makeContainer();

      expect(await settled(container), [
        ('sent', 'Dona Iraci'),
        ('device-a', 'Dona Teresa'),
        ('device-b', null),
      ]);
    });

    test('a page that is not JSON leaves the device\'s', () async {
      final container = makeContainer();
      server.pages
          .putIfAbsent('proj-1', Completer.new)
          .completeError(const FormatException('<html>'));

      expect(await settled(container), [
        ('sent', 'Dona Iraci'),
        ('device-a', 'Dona Teresa'),
        ('device-b', null),
      ]);
    });

    test('a recording being re-sent shows the device\'s state', () async {
      await onDevice('resent', 7, serverId: 's-resent', status: 'uploading');
      final container = makeContainer();
      answer('proj-1', [_onServer('s-resent', 7), _onServer('s-sent', 5)]);
      await settled(container);

      expect(
        [
          for (final r in container.read(latestRecordingsProvider).requireValue)
            (r.recording.id, r.recording.uploadStatus),
        ],
        [
          ('resent', 'uploading'),
          ('s-sent', 'verified'),
          ('device-a', 'local'),
          ('device-b', 'local'),
        ],
      );
    });

    test('an answer waiting to be sent shows the device\'s row, which owes '
        'it; a refused one shows the server\'s copy', () async {
      final storyteller = encodePendingMetadataFields({
        PendingMetadataField.storyteller,
      });
      await onDevice(
        'owes',
        7,
        serverId: 's-owes',
        metadataStatus: MetadataSyncStatus.pending,
        owedJson: storyteller,
      );
      await onDevice(
        'refused',
        6,
        serverId: 's-refused',
        metadataStatus: MetadataSyncStatus.failedForbidden,
        owedJson: storyteller,
      );
      final container = makeContainer();
      answer('proj-1', [_onServer('s-owes', 7), _onServer('s-refused', 6)]);
      await settled(container);

      expect(
        [
          for (final r in container.read(latestRecordingsProvider).requireValue)
            (r.recording.id, r.recording.hasPendingMetadata),
        ].take(2),
        [('owes', true), ('s-refused', false)],
      );
    });

    test('a late answer of the previous project never shows', () async {
      await onDevice('other-device', 2, projectId: 'proj-2');
      final container = makeContainer();
      for (var i = 0; i < 50 && !server.pages.containsKey('proj-1'); i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(server.pages.containsKey('proj-1'), isTrue);

      final shown = <String>{};
      container.listen(latestRecordingsProvider, (_, next) {
        shown.addAll([
          for (final r in next.valueOrNull ?? const <LatestRecording>[])
            r.recording.id,
        ]);
      });
      (container.read(projectNotifierProvider.notifier) as _SwitchableProject)
          .switchTo('proj-2');
      answer('proj-1', [_onServer('s-new', 6)]);
      await settled(container);
      expect(shown, {'other-device'});

      answer('proj-2', [_onServer('other-server', 7)]);
      expect(
        [for (final (id, _) in await settled(container)) id],
        ['other-server', 'other-device'],
      );
    });
    test(
      'a storyteller made on the device keeps the name once its recording is sent',
      () async {
        await teller('st-local', 'Dona Rosa', serverId: 'st-server');
        await onDevice('mine', 7, tellerId: 'st-local');
        final container = makeContainer();
        answer('proj-1', []);
        expect((await settled(container)).first, ('mine', 'Dona Rosa'));

        await (db.update(
          db.localRecordings,
        )..where((r) => r.id.equals('mine'))).write(
          const LocalRecordingsCompanion(
            serverId: Value('s-mine'),
            uploadStatus: Value('uploaded'),
          ),
        );
        refresh(container);
        answer('proj-1', [_onServer('s-mine', 7, tellerId: 'st-server')]);

        expect((await settled(container)).first, ('s-mine', 'Dona Rosa'));
      },
    );

    test('a first read the server fails leaves the device\'s recordings, no '
        'failure', () async {
      final container = makeContainer();
      server.pages
          .putIfAbsent('proj-1', Completer.new)
          .completeError(const ServerException(statusCode: 500));

      final ids = [for (final (id, _) in await settled(container)) id];

      expect(ids, ['sent', 'device-a', 'device-b']);
      expect(container.read(latestRecordingsProvider).hasError, isFalse);
    });

    for (final failure in <Object>[
      const ServerException(statusCode: 500),
      http.ClientException('Connection refused'),
      const SocketException('Connection refused'),
    ]) {
      test(
        'a refresh the server fails with ${failure.runtimeType} still shows a recording just made',
        () async {
          final container = makeContainer();
          answer('proj-1', [_onServer('s-sent', 5)]);
          await settled(container);

          await onDevice('just-made', 8);
          refresh(container);
          await settled(container);
          server.pages
              .putIfAbsent('proj-1', Completer.new)
              .completeError(failure);

          expect(
            [for (final (id, _) in await settled(container)) id],
            ['just-made', 'sent', 'device-a', 'device-b'],
          );
        },
      );
    }
  });
}
