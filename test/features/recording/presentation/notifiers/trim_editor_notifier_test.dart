/// Unit tests for TrimEditorNotifier (ENG-193): the split-persist orchestration
/// and editing state extracted from the trim editor screen. Drives the notifier
/// through a ProviderContainer with the platform IO seams faked, so the save
/// paths (web + native) and load resolution are characterized without a device.
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/services/local_segment_exporter.dart';
import 'package:oral_collector/features/recording/data/services/recording_boost_persister.dart';
import 'package:oral_collector/features/recording/data/services/recording_split_persister.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/server_recording.dart';
import 'package:oral_collector/features/recording/domain/entities/split_segment_request.dart';
import 'package:oral_collector/features/recording/domain/entities/split_status.dart';
import 'package:oral_collector/features/recording/domain/repositories/recording_api_repository.dart';
import 'package:oral_collector/features/recording/domain/volume_step.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/trim_editor_state.dart';
import 'package:oral_collector/features/recording/presentation/trim_edit_decision.dart';
import 'package:oral_collector/features/sync/data/providers.dart';
import 'package:oral_collector/features/sync/domain/repositories/sync_engine.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';

import '../../../../support/signed_in.dart';

const recordingId = 'rec-1';

/// What the exporter returns for a boost-only save: the whole clip, re-encoded.
const boostedSpec = SplitSegmentSpec(
  id: 'c0',
  title: 'Story',
  localFilePath: '/out/boosted.m4a',
  durationSeconds: 10,
  fileSizeBytes: 2048,
);

/// Stands in for the server, holding the set of recordings it knows about, so a
/// test can ask what survived a save rather than which methods were called.
class _FakeApiRepo implements RecordingApiRepository {
  _FakeApiRepo({
    this.getRecordingImpl,
    Set<String>? serverRecordings,
    List<Object> statuses = const [
      SplitStatus(state: SplitState.done, partIds: ['child-1', 'child-2']),
    ],
  }) : serverRecordings = serverRecordings ?? <String>{},
       _statuses = [...statuses];

  final Future<ServerRecording> Function(String id)? getRecordingImpl;

  /// The ids the server still has.
  final Set<String> serverRecordings;

  String? splitServerId;
  List<SplitSegmentRequest>? splitSegments;
  final List<Object> _statuses;
  int statusReads = 0;

  @override
  Future<ServerRecording> getRecording(String id) =>
      (getRecordingImpl ?? (_) => throw StateError('getRecording unexpected'))(
        id,
      );

  @override
  Future<void> deleteRecording(String serverId) async {
    serverRecordings.remove(serverId);
  }

  @override
  Future<void> splitRecording({
    required String serverId,
    required List<SplitSegmentRequest> segments,
  }) async {
    splitServerId = serverId;
    splitSegments = segments;
  }

  @override
  Future<SplitStatus> splitStatus(String serverId) async {
    statusReads++;
    final next = _statuses.length > 1
        ? _statuses.removeAt(0)
        : _statuses.single;
    if (next is SplitStatus) return next;
    throw next;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected');
}

class _ExporterSpy {
  _ExporterSpy.throwing() : cannedSpecs = const [], throwOnCall = true;
  _ExporterSpy.returning(this.cannedSpecs) : throwOnCall = false;
  _ExporterSpy.writing() : cannedSpecs = null, throwOnCall = false;

  final List<SplitSegmentSpec>? cannedSpecs;
  final bool throwOnCall;

  String? sourceFilePath;
  List<SegmentExportSpec>? segments;
  double? gainDb;
  bool? boostOnly;
  String? originalTitle;
  String? parentGenreId;

  Future<List<SplitSegmentSpec>> call(
    ExportLocalSegmentsRequest request,
  ) async {
    sourceFilePath = request.sourceFilePath;
    segments = request.segments;
    gainDb = request.gainDb;
    boostOnly = request.boostOnly;
    originalTitle = request.originalTitle;
    parentGenreId = request.parentGenreId;
    if (throwOnCall) throw Exception('ffmpeg failed');
    return cannedSpecs ??
        [
          for (final (k, s) in request.segments.indexed)
            SplitSegmentSpec(
              id: 'c$k',
              title: request.originalTitle,
              localFilePath: '/out/$k.m4a',
              durationSeconds: s.endSeconds - s.startSeconds,
              fileSizeBytes: 10,
              genreOverride: s.genreOverride,
              subcategoryOverride: s.subcategoryOverride,
              registerOverride: s.registerOverride,
            ),
        ];
  }
}

class _FakePersister extends RecordingSplitPersister {
  _FakePersister({
    required super.localRepo,
    required super.stopUpload,
    required super.triggerUpload,
    super.trashParent,
  });

  LocalRecordingEntity? persistedParent;
  List<SplitSegmentSpec>? persistedSegments;

  @override
  Future<List<String>> persist({
    required LocalRecordingEntity parent,
    required List<SplitSegmentSpec> segments,
    required String? maker,
  }) async {
    persistedParent = parent;
    persistedSegments = segments;
    return segments.map((s) => s.id).toList();
  }
}

class _StopSpy extends Fake implements SyncEngine {
  _StopSpy(this._repo);
  final LocalRecordingRepository _repo;
  Future<LocalRecording?>? rowWhenStopped;

  @override
  void stopUpload(String recordingId) =>
      rowWhenStopped = _repo.getRecordingById(recordingId);
}

class _FakeSyncNotifier extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
  @override
  Future<void> processQueue() async {}
}

ServerRecording _serverRecording(String id) => ServerRecording(
  id: id,
  projectId: 'proj',
  genreId: 'g0',
  durationSeconds: 30,
  fileSizeBytes: 1000,
  format: 'm4a',
  uploadStatus: 'verified',
  cleaningStatus: 'cleaned',
  recordedAt: DateTime.utc(2026, 5, 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late LocalRecordingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRecordingRepository(db);
  });
  tearDown(() => db.close());

  Future<LocalRecording> seed({
    String? serverId,
    String localFilePath = '/audio/in.m4a',
  }) async {
    await repo.insertRecording(
      LocalRecordingsCompanion(
        id: const Value(recordingId),
        projectId: const Value('proj'),
        genreId: const Value('g0'),
        subcategoryId: const Value('sub0'),
        registerId: const Value('reg0'),
        title: const Value('Story'),
        description: const Value('By the river'),
        storytellerId: const Value('teller-1'),
        durationSeconds: const Value(30.0),
        fileSizeBytes: const Value(1000),
        format: const Value('m4a'),
        localFilePath: Value(localFilePath),
        uploadStatus: const Value('local'),
        cleaningStatus: const Value('cleaned'),
        serverId: Value(serverId),
        recordedAt: Value(DateTime.utc(2026, 5, 1)),
      ),
    );
    return (await repo.getRecordingById(recordingId))!;
  }

  ProviderContainer makeContainer({
    RecordingApiRepository? api,
    _ExporterSpy? exporter,
    _FakePersister Function(_FakePersister)? capturePersister,
    bool useRealSplitPersister = false,
    SyncEngine? engine,
    int asks = 3,
  }) {
    final container = ProviderContainer(
      overrides: [
        splitWaitProvider.overrideWithValue((every: Duration.zero, asks: asks)),
        localRecordingRepositoryProvider.overrideWithValue(repo),
        recordingApiRepositoryProvider.overrideWithValue(api ?? _FakeApiRepo()),
        syncNotifierProvider.overrideWith(_FakeSyncNotifier.new),
        if (exporter != null)
          localSegmentExporterProvider.overrideWithValue(exporter.call),
        // Both persisters run for real against the in-memory database, minus
        // the one seam a VM test cannot have: archiving the replaced file needs
        // the documents directory, which is a platform channel.
        recordingBoostPersisterProvider.overrideWithValue(
          ({required localRepo, required triggerUpload, trashPrevious}) =>
              RecordingBoostPersister(
                localRepo: localRepo,
                triggerUpload: triggerUpload,
              ),
        ),
        authNotifierProvider.overrideWith(() => SignedInAs('ana')),
        if (engine != null) syncEngineProvider.overrideWithValue(engine),
        if (useRealSplitPersister)
          recordingSplitPersisterProvider.overrideWithValue(
            ({
              required localRepo,
              required stopUpload,
              required triggerUpload,
              trashParent,
            }) => RecordingSplitPersister(
              localRepo: localRepo,
              stopUpload: stopUpload,
              triggerUpload: triggerUpload,
              trashParent: trashParent,
            ),
          ),
        if (capturePersister != null)
          recordingSplitPersisterProvider.overrideWithValue(
            ({
              required localRepo,
              required stopUpload,
              required triggerUpload,
              trashParent,
            }) => capturePersister(
              _FakePersister(
                localRepo: localRepo,
                stopUpload: stopUpload,
                triggerUpload: triggerUpload,
                trashParent: trashParent,
              ),
            ),
          ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  TrimEditorNotifier notifierOf(ProviderContainer c) =>
      c.read(trimEditorProvider(recordingId).notifier);
  TrimEditorState stateOf(ProviderContainer c) =>
      c.read(trimEditorProvider(recordingId));

  group('load', () {
    test('native: resolves a local recording by id', () async {
      final recording = await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);

      expect(stateOf(c).recording?.id, recording.id);
      expect(stateOf(c).unavailable, isNull);
      expect(stateOf(c).loadError, isNull);
    });

    test('native: falls back to lookup by server id', () async {
      await seed(serverId: 'srv-9');
      final c = makeContainer();
      // The screen id misses getRecordingById and hits getRecordingByServerId.
      await c.read(trimEditorProvider('srv-9').notifier).load(isWeb: false);

      expect(c.read(trimEditorProvider('srv-9')).recording?.serverId, 'srv-9');
    });

    test('native: a 404 from the server leaves a not-found state', () async {
      final api = _FakeApiRepo(
        getRecordingImpl: (_) async =>
            throw const ValidationException(statusCode: 404),
      );
      final c = makeContainer(api: api);
      await notifierOf(c).load(isWeb: false);

      expect(stateOf(c).recording, isNull);
      expect(stateOf(c).isLoading, isFalse);
      expect(stateOf(c).loadError, isNull);
    });

    test('native: a non-404 error is surfaced as a load error', () async {
      const error = ServerException(statusCode: 500);
      final api = _FakeApiRepo(getRecordingImpl: (_) async => throw error);
      final c = makeContainer(api: api);
      await notifierOf(c).load(isWeb: false);

      expect(stateOf(c).loadError, same(error));
      expect(stateOf(c).isLoading, isFalse);
      expect(stateOf(c).recording, isNull);
    });

    test('web: loads the recording from the server', () async {
      final api = _FakeApiRepo(
        getRecordingImpl: (_) async => _serverRecording('srv-web'),
      );
      final c = makeContainer(api: api);
      await notifierOf(c).load(isWeb: true);

      expect(stateOf(c).recording?.id, 'srv-web');
      // The server carries no on-device file, so the server->entity projection
      // leaves localFilePath empty.
      expect(stateOf(c).recording?.localFilePath, '');
      expect(stateOf(c).loadError, isNull);
    });

    test('native: falls back to the server when no local row exists', () async {
      final api = _FakeApiRepo(
        getRecordingImpl: (_) async => _serverRecording('srv-fallback'),
      );
      final c = makeContainer(api: api);
      // No seed: both local lookups miss, so the load fetches from the server.
      await notifierOf(c).load(isWeb: false);

      expect(stateOf(c).recording?.id, 'srv-fallback');
      expect(stateOf(c).loadError, isNull);
    });
  });

  group('editing mutations', () {
    test('setSplitPoints prunes out-of-range exclusions', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(seconds: 10));
      notifierOf(c).setSplitPoints([0.3, 0.6]); // 3 segments
      notifierOf(c).toggleExclude(2);
      expect(stateOf(c).excludedSegments, {2});

      notifierOf(c).setSplitPoints([0.5]); // back to 2 segments
      expect(stateOf(c).excludedSegments, isEmpty);
    });

    Future<ProviderContainer> opened(Duration total) async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: total);
      return c;
    }

    List<(int, int)> keptOf(ProviderContainer c) => [
      for (final part in stateOf(c).keptParts)
        (
          stateOf(c).partStart(part).inSeconds,
          stateOf(c).partEnd(part).inSeconds,
        ),
    ];

    test('a part taken out stays out when an earlier division is taken '
        'back', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1))
        ..divideAt(const Duration(minutes: 2))
        ..toggleExclude(2);

      notifierOf(c).setSplitPoints(stateOf(c).splitPoints.sublist(1));

      expect(stateOf(c).segmentCount, 2);
      expect(keptOf(c), [(0, 120)]);
    });

    test('taking back an earlier division leaves the same part out', () async {
      final c = await opened(const Duration(minutes: 4));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1))
        ..divideAt(const Duration(minutes: 2))
        ..divideAt(const Duration(minutes: 3))
        ..toggleExclude(2);

      notifierOf(c).setSplitPoints(stateOf(c).splitPoints.sublist(1));

      expect(keptOf(c), [(0, 120), (180, 240)]);
    });

    test('«Desfazer a última» takes back the last division, and the part '
        'taken out after it no longer exists', () async {
      final c = await opened(const Duration(minutes: 3, seconds: 12));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1, seconds: 12))
        ..divideAt(const Duration(minutes: 2, seconds: 5))
        ..toggleExclude(2);

      notifierOf(c).undoLastDivision();

      expect(keptOf(c), [(0, 72), (72, 192)]);
    });

    test('«Dividir aqui» 100 ms from a division adds nothing, and 250 ms '
        'from it divides', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(milliseconds: 48100))
        ..divideAt(const Duration(seconds: 48));

      expect(keptOf(c), [(0, 48), (48, 180)]);

      notifierOf(c).divideAt(const Duration(milliseconds: 48350));

      expect(stateOf(c).segmentCount, 3);
    });

    test('«Dividir aqui» adds nothing outside what «Cortar» keeps', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..setStart(12 / 180)
        ..setEnd(170 / 180)
        ..divideAt(const Duration(seconds: 5))
        ..divideAt(const Duration(milliseconds: 12100))
        ..divideAt(const Duration(milliseconds: 169900))
        ..divideAt(const Duration(seconds: 175))
        ..divideAt(const Duration(seconds: 90));

      expect(keptOf(c), [(12, 90), (90, 170)]);
    });

    test('taking back a division beside a short kept part keeps it', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(seconds: 30))
        ..divideAt(const Duration(seconds: 33))
        ..toggleExclude(2)
        ..undoLastDivision();

      expect(keptOf(c), [(0, 30), (30, 180)]);
    });

    test('dividing a part taken out keeps both halves out', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1))
        ..toggleExclude(1)
        ..setSplitPoints([1 / 3, 2 / 3]);

      expect(keptOf(c), [(0, 60)]);
    });

    test('taking back a division between two parts taken out leaves the '
        'joined part out', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1))
        ..toggleExclude(1)
        ..divideAt(const Duration(minutes: 2))
        ..undoLastDivision();

      expect(keptOf(c), [(0, 60)]);
    });

    test('moving a division keeps the part taken out', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..setSplitPoints([0.5])
        ..toggleExclude(1)
        ..setSplitPoints([0.45]);

      expect(keptOf(c), [(0, 81)]);
    });

    test('«Dividir aqui» adds nothing inside a stretch taken out', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..confirmExcludedRange(startFraction: 1 / 3, endFraction: 0.5)
        ..divideAt(const Duration(seconds: 75));

      expect(stateOf(c).splitPoints, isEmpty);
    });

    List<(int, int)> partsOf(ProviderContainer c) => [
      for (final part in stateOf(c).divisionParts)
        ((part.start * 180).round(), (part.end * 180).round()),
    ];

    test('a start moved past a division and back keeps the division; past '
        'it, the division does not count', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1))
        ..setStart(80 / 180);

      expect(partsOf(c), [(80, 180)]);
      expect(stateOf(c).countedSplits, isEmpty);

      notifierOf(c).setStart(10 / 180);

      expect(partsOf(c), [(10, 60), (60, 180)]);
      expect(stateOf(c).countedSplits, [60 / 180]);
    });

    test('an end moved within 250 ms of a division lands on it, and the '
        'division counts again when the end comes back', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 2))
        ..setEnd(120.1 / 180);

      expect(stateOf(c).endFraction, 120 / 180);
      expect(partsOf(c), [(0, 120)]);

      notifierOf(c).setEnd(1);

      expect(partsOf(c), [(0, 120), (120, 180)]);
    });

    test(
      '«Desfazer a última» takes back the last division that counts',
      () async {
        final c = await opened(const Duration(minutes: 3));
        notifierOf(c)
          ..divideAt(const Duration(minutes: 1))
          ..divideAt(const Duration(seconds: 30))
          ..setStart(40 / 180)
          ..undoLastDivision()
          ..setStart(0);

        expect(partsOf(c), [(0, 30), (30, 180)]);
      },
    );

    test('a division leaves «Cortar» nothing to save, and with a stretch out '
        'it still removes the stretch', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c).divideAt(const Duration(minutes: 1));

      expect(stateOf(c).cutDecision.canSave, isFalse);

      notifierOf(
        c,
      ).confirmExcludedRange(startFraction: 120 / 180, endFraction: 1);
      expect(
        stateOf(c).cutDecision.localModeFor(TrimSaveMode.split),
        TrimSaveMode.removeStretch,
      );
    });

    List<List<(int, int)>> keptByPart(ProviderContainer c) => [
      for (final part in stateOf(c).divisionParts)
        [
          for (final k in part.kept)
            (
              stateOf(c).partStart(k).inSeconds,
              stateOf(c).partEnd(k).inSeconds,
            ),
        ],
    ];

    List<bool> outByPart(ProviderContainer c) => [
      for (final part in stateOf(c).divisionParts) part.out,
    ];

    test('a stretch taken out never makes a part: it leaves its part '
        'shorter', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(seconds: 90))
        ..confirmExcludedRange(startFraction: 30 / 180, endFraction: 50 / 180);

      expect(keptByPart(c), [
        [(0, 30), (50, 90)],
        [(90, 180)],
      ]);
      expect(outByPart(c), [false, false]);
    });

    test('a stretch across a division is taken from each part, and a part '
        'left with no audio is out', () async {
      final c = await opened(const Duration(minutes: 3));
      notifierOf(c)
        ..divideAt(const Duration(seconds: 90))
        ..divideAt(const Duration(seconds: 100))
        ..confirmExcludedRange(startFraction: 80 / 180, endFraction: 110 / 180);

      expect(keptByPart(c), [
        [(0, 80)],
        <(int, int)>[],
        [(110, 180)],
      ]);
      expect(outByPart(c), [false, true, false]);
    });

    test('toggleExclude refuses to exclude the last kept segment', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(seconds: 10));
      notifierOf(c).setSplitPoints([0.5]); // 2 segments
      expect(notifierOf(c).toggleExclude(0), isTrue);
      // Only segment 1 is kept; excluding it would leave none.
      expect(notifierOf(c).toggleExclude(1), isFalse);
      expect(stateOf(c).excludedSegments, {0});
    });

    test('setGain updates only the gain', () async {
      final c = makeContainer();
      notifierOf(c).setGain(VolumeStep.louder);
      expect(stateOf(c).gainDb, 6.0);
    });

    test('setSegmentTaxonomy classifies just the one part', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).setSplitPoints([0.5]); // 2 segments
      notifierOf(c).setSegmentTaxonomy(
        index: 1,
        genreId: 'gOne',
        subcategoryId: null,
        registerId: null,
      );
      expect(stateOf(c).effectiveGenre(0), stateOf(c).recording!.genreId);
      expect(stateOf(c).effectiveGenre(1), 'gOne');
    });

    (String, String?, String?) classificationOf(ProviderContainer c, int i) => (
      stateOf(c).effectiveGenre(i),
      stateOf(c).effectiveSubcategory(i),
      stateOf(c).effectiveRegister(i),
    );

    Future<ProviderContainer> twoParts() async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..setSplitPoints([0.5])
        ..setSegmentTaxonomy(
          index: 0,
          genreId: 'poetic',
          subcategoryId: 'legend',
          registerId: 'ceremonial',
        );
      return c;
    }

    test('«Igual à parte 1» gives Parte 2 the genre, subcategory and speech '
        'of Parte 1; Parte 1 has no part before it', () async {
      final c = await twoParts();

      notifierOf(c).copyFromPrevious(1);
      expect(classificationOf(c, 1), ('poetic', 'legend', 'ceremonial'));

      notifierOf(c).sameAsRecording(1);
      notifierOf(c).copyFromPrevious(0);
      expect(classificationOf(c, 0), ('poetic', 'legend', 'ceremonial'));
      expect(stateOf(c).hasOwnClassification(1), isFalse);
    });

    test('«Igual à gravação» gives the part back the recording\'s '
        'classification', () async {
      final c = await twoParts();

      notifierOf(c).sameAsRecording(0);

      expect(stateOf(c).hasOwnClassification(0), isFalse);
      expect(classificationOf(c, 0), ('g0', 'sub0', 'reg0'));
    });

    test('«Aplicar a todas as partes» gives every part the classification of '
        'the part open, or the recording\'s when it has none', () async {
      final c = await twoParts();

      notifierOf(c).classifyAllLike(0);
      expect(classificationOf(c, 1), ('poetic', 'legend', 'ceremonial'));

      notifierOf(c)
        ..sameAsRecording(1)
        ..classifyAllLike(1);
      expect(stateOf(c).hasOwnClassification(0), isFalse);
      expect(stateOf(c).hasOwnClassification(1), isFalse);
    });

    test('«Juntar tudo de novo» leaves one part, nothing taken out, no part '
        'classification and nothing to save', () async {
      final c = await opened(const Duration(minutes: 3, seconds: 12));
      notifierOf(c)
        ..divideAt(const Duration(minutes: 1, seconds: 12))
        ..divideAt(const Duration(minutes: 2, seconds: 5))
        ..toggleExclude(2)
        ..setSegmentTaxonomy(
          index: 0,
          genreId: 'gOther',
          subcategoryId: null,
          registerId: null,
        );

      expect(outByPart(c), [false, false, true]);
      expect(stateOf(c).hasOwnClassification(0), isTrue);

      notifierOf(c).joinAll();

      expect(stateOf(c).splitPoints, isEmpty);
      expect(stateOf(c).excludedSegments, isEmpty);
      expect(outByPart(c), [false]);
      expect(stateOf(c).segGenreBySig, isEmpty);
      expect(stateOf(c).segSubcatBySig, isEmpty);
      expect(stateOf(c).segRegisterBySig, isEmpty);
      expect(stateOf(c).decision.canSave, isFalse);
    });
  });

  group('saveSplit', () {
    Future<void> prepareEditableState(ProviderContainer c) async {
      c.listen(trimEditorProvider(recordingId), (_, _) {});
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(seconds: 10));
      notifierOf(c).setSplitPoints([0.5]);
    }

    /// A gain change and no cut points — the mode the editor calls boost-only.
    Future<void> prepareGainOnlyState(
      ProviderContainer c, {
      VolumeStep step = VolumeStep.louder,
    }) async {
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(seconds: 10));
      notifierOf(c).setGain(step);
    }

    test(
      'native: exports kept segments and hands them to the persister',
      () async {
        final recording = await seed();
        final exporter = _ExporterSpy.returning(const [
          SplitSegmentSpec(
            id: 'c0',
            title: 'Story (1/2)',
            localFilePath: '/out/0.m4a',
            durationSeconds: 5,
            fileSizeBytes: 10,
          ),
          SplitSegmentSpec(
            id: 'c1',
            title: 'Story (2/2)',
            localFilePath: '/out/1.m4a',
            durationSeconds: 5,
            fileSizeBytes: 10,
          ),
        ]);
        _FakePersister? created;
        final c = makeContainer(
          exporter: exporter,
          capturePersister: (p) => created = p,
        );
        await prepareEditableState(c);

        final outcome = await notifierOf(
          c,
        ).saveSplit(isWeb: false, localeTag: 'en');

        expect(exporter.sourceFilePath, '/audio/in.m4a');
        expect(exporter.segments, hasLength(2));
        expect(exporter.boostOnly, isFalse);
        expect(exporter.parentGenreId, 'g0');
        expect(created?.persistedParent?.id, recording.id);
        expect(created?.persistedSegments?.map((s) => s.id), ['c0', 'c1']);
        expect(outcome, isA<TrimSaveSucceeded>());
        expect((outcome as TrimSaveSucceeded).mode, TrimSaveMode.split);
        expect(outcome.keptCount, 2);
        expect(outcome.excludedCount, 0);
      },
    );

    test('web: posts split-segment requests to the api', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);
      await prepareEditableState(c);

      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: true, localeTag: 'en');

      expect(api.splitServerId, 'srv-9');
      expect(api.splitSegments, hasLength(2));
      expect(api.splitSegments!.first.startSeconds, 0.0);
      expect(api.splitSegments!.first.endSeconds, 5.0);
      expect(api.splitSegments!.first.gainDb, isNull); // no gain change
      expect((outcome as TrimSaveSucceeded).recordingIds, [
        'child-1',
        'child-2',
      ]);
    });

    for (final failedRequest in const <AppException>[
      NetworkException(),
      TimeoutException(),
      ServerException(statusCode: 503),
    ]) {
      test(
        'web: waits on the server while it divides, and a status request '
        'that fails with ${failedRequest.runtimeType} is asked again',
        () async {
          await seed(serverId: 'srv-9');
          final c = makeContainer(
            api: _FakeApiRepo(
              statuses: [
                const SplitStatus(state: SplitState.running),
                failedRequest,
                const SplitStatus(
                  state: SplitState.done,
                  partIds: ['child-1', 'child-2', 'child-3'],
                ),
              ],
            ),
          );
          await prepareEditableState(c);

          final outcome = await notifierOf(
            c,
          ).saveSplit(isWeb: true, localeTag: 'en');

          expect((outcome as TrimSaveSucceeded).keptCount, 3);
          expect(outcome.recordingIds, ['child-1', 'child-2', 'child-3']);
        },
      );
    }

    test('web retry: while the server still divides, it waits on the status '
        'and asks for no second division', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo(
        statuses: [
          const SplitStatus(state: SplitState.running),
          const SplitStatus(
            state: SplitState.done,
            partIds: ['child-1', 'child-2'],
          ),
        ],
      );
      final c = makeContainer(api: api);
      await prepareEditableState(c);

      final outcome = await notifierOf(c).resumeServerSave();

      expect(api.splitServerId, isNull);
      expect((outcome! as TrimSaveSucceeded).recordingIds, [
        'child-1',
        'child-2',
      ]);
    });

    for (final state in [SplitState.failed, SplitState.notStarted]) {
      test('web retry: when the division is ${state.name}, nothing is in '
          'flight, and nothing is asked of the server', () async {
        await seed(serverId: 'srv-9');
        final api = _FakeApiRepo(statuses: [SplitStatus(state: state)]);
        final c = makeContainer(api: api);
        await prepareEditableState(c);

        expect(await notifierOf(c).resumeServerSave(), isNull);
        expect(api.splitServerId, isNull);
      });
    }

    test('web retry: a status request that fails is a failed save, and '
        'nothing is divided', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo(statuses: [const NetworkException()]);
      final c = makeContainer(api: api);
      await prepareEditableState(c);

      final outcome = await notifierOf(c).resumeServerSave();

      expect(outcome, isA<TrimSaveFailed>());
      expect(api.splitServerId, isNull);
      expect(stateOf(c).isSaving, isFalse);
    });

    test('web retry: a status the editor cannot understand while it waits '
        'fails the save and frees the editor', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo(
        statuses: [
          const SplitStatus(state: SplitState.running),
          const ParseException(field: 'splitting_status', expected: 'String'),
        ],
      );
      final c = makeContainer(api: api);
      await prepareEditableState(c);

      final outcome = await notifierOf(c).resumeServerSave();

      expect(outcome, isA<TrimSaveFailed>());
      expect(stateOf(c).isSaving, isFalse);
    });

    test('web: leaving the editor stops asking the server about the '
        'division', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo(
        statuses: [const SplitStatus(state: SplitState.running)],
      );
      final c = makeContainer(api: api, asks: 200);
      await prepareEditableState(c);

      final saving = notifierOf(c).saveSplit(isWeb: true, localeTag: 'en');
      while (api.statusReads < 2) {
        await Future<void>.delayed(Duration.zero);
      }
      c.dispose();
      final readsWhenLeft = api.statusReads;
      await saving;

      expect(api.statusReads, readsWhenLeft);
    });

    test('web: a status the editor cannot understand fails the save at '
        'once, without asking again', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo(
        statuses: [
          const ParseException(field: 'splitting_status', expected: 'String'),
          const SplitStatus(state: SplitState.done, partIds: ['child-1']),
        ],
      );
      final c = makeContainer(api: api);
      await prepareEditableState(c);

      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: true, localeTag: 'en');

      expect(outcome, isA<TrimSaveFailed>());
      expect(api.statusReads, 1);
    });

    test(
      'web: a division the server reports failed is a failed save',
      () async {
        await seed(serverId: 'srv-9');
        final c = makeContainer(
          api: _FakeApiRepo(
            statuses: [const SplitStatus(state: SplitState.failed)],
          ),
        );
        await prepareEditableState(c);

        final outcome = await notifierOf(
          c,
        ).saveSplit(isWeb: true, localeTag: 'en');

        expect(outcome, isA<TrimSaveFailed>());
        expect(stateOf(c).isSaving, isFalse);
      },
    );

    test('web: a division not finished within the wait is still running, '
        'never divided', () async {
      await seed(serverId: 'srv-9');
      final c = makeContainer(
        api: _FakeApiRepo(
          statuses: [const SplitStatus(state: SplitState.running)],
        ),
      );
      await prepareEditableState(c);

      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: true, localeTag: 'en');

      expect(outcome, isA<TrimSaveStillRunning>());
    });

    for (final (step, gainDb) in [
      (VolumeStep.louder, 6.0),
      (VolumeStep.quieter, -6.0),
    ]) {
      test('native, nothing cut, ${step.name}: exports the whole clip at '
          '$gainDb dB and keeps the recording', () async {
        await seed();
        final exporter = _ExporterSpy.returning(const [boostedSpec]);
        final c = makeContainer(exporter: exporter);
        await prepareGainOnlyState(c, step: step);

        final outcome = await notifierOf(
          c,
        ).saveSplit(isWeb: false, localeTag: 'en');

        expect(exporter.boostOnly, isTrue);
        expect(exporter.segments, hasLength(1));
        expect(exporter.gainDb, gainDb);
        expect((outcome as TrimSaveSucceeded).mode, TrimSaveMode.boostOnly);
        expect((await repo.getAllLocalRecordings()).single.id, recordingId);
      });
    }

    test(
      'web, nothing divided, quieter: the one segment carries -6 dB',
      () async {
        await seed(serverId: 'srv-9');
        final api = _FakeApiRepo();
        final c = makeContainer(api: api);
        await prepareGainOnlyState(c, step: VolumeStep.quieter);

        await notifierOf(c).saveSplit(isWeb: true, localeTag: 'en');

        expect(api.splitSegments?.map((s) => s.gainDb), [-6.0]);
      },
    );

    test('web, normal alone: nothing is saved', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);
      await prepareGainOnlyState(c);
      notifierOf(c).setGain(VolumeStep.normal);

      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: true, localeTag: 'en');

      expect(outcome, isA<TrimSaveAborted>());
      expect(api.splitSegments, isNull);
    });

    test('web, normal with a division: the segments carry no gain', () async {
      await seed(serverId: 'srv-9');
      final api = _FakeApiRepo();
      final c = makeContainer(api: api);
      await prepareGainOnlyState(c);
      notifierOf(c).setGain(VolumeStep.normal);
      notifierOf(c).setSplitPoints([0.5]);

      await notifierOf(c).saveSplit(isWeb: true, localeTag: 'en');

      expect(api.splitSegments?.map((s) => s.gainDb), [null, null]);
    });

    // ENG-402. A save with no cut points is not a split: it updates the story
    // it was opened on. It used to delete that story and insert a new one, and
    // the matching remote delete is best-effort — so an offline boost left the
    // server holding two live recordings and the project counted the story
    // twice.
    group('native boost-only keeps the recording it edited', () {
      test('one row survives, with the same id and serverId', () async {
        await seed(serverId: 'srv-1');
        final c = makeContainer(
          exporter: _ExporterSpy.returning(const [boostedSpec]),
        );
        await prepareGainOnlyState(c);

        await notifierOf(c).saveSplit(isWeb: false, localeTag: 'en');

        final all = await repo.getAllLocalRecordings();
        expect(all, hasLength(1));
        expect(all.single.id, recordingId);
        expect(all.single.serverId, 'srv-1');
      });

      test('the row points at the boosted audio', () async {
        await seed(serverId: 'srv-1');
        final c = makeContainer(
          exporter: _ExporterSpy.returning(const [boostedSpec]),
        );
        await prepareGainOnlyState(c);

        await notifierOf(c).saveSplit(isWeb: false, localeTag: 'en');

        final row = (await repo.getRecordingById(recordingId))!;
        expect(row.localFilePath, '/out/boosted.m4a');
        expect(row.fileSizeBytes, 2048);
      });

      test('the server keeps the recording it already had', () async {
        await seed(serverId: 'srv-1');
        final api = _FakeApiRepo(serverRecordings: {'srv-1'});
        final c = makeContainer(
          api: api,
          exporter: _ExporterSpy.returning(const [boostedSpec]),
        );
        await prepareGainOnlyState(c);

        await notifierOf(c).saveSplit(isWeb: false, localeTag: 'en');

        expect(api.serverRecordings, {'srv-1'});
      });
    });

    List<List<Object>> exported(_ExporterSpy e) => [
      for (final s in e.segments!)
        [
          s.startSeconds.round(),
          s.endSeconds.round(),
          for (final r in s.removed)
            [r.startSeconds.round(), r.endSeconds.round()],
        ],
    ];

    test('native with cut points is still a split: the original is replaced '
        'by its parts kept, whatever «Cortar» took off, with its details '
        'unless a part has its own, and its audio in the trash', () async {
      final docs = Directory.systemTemp.createTempSync('parts_save_');
      addTearDown(() => docs.deleteSync(recursive: true));
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final original = File('${docs.path}/in.m4a')..writeAsBytesSync([1, 2]);
      final other = File('${docs.path}/other.m4a')..writeAsBytesSync([3]);
      await seed(serverId: 'srv-1', localFilePath: original.path);
      final api = _FakeApiRepo(serverRecordings: {'srv-1'});
      final exporter = _ExporterSpy.writing();
      final engine = _StopSpy(repo);
      final c = makeContainer(
        api: api,
        engine: engine,
        useRealSplitPersister: true,
        exporter: exporter,
      );
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..completeLoad(totalDuration: const Duration(seconds: 192))
        ..setStart(12 / 192)
        ..divideAt(const Duration(seconds: 72))
        ..divideAt(const Duration(seconds: 125))
        ..toggleExclude(2)
        ..setSegmentTaxonomy(
          index: 1,
          genreId: 'g1',
          subcategoryId: 'sub1',
          registerId: 'reg1',
        );

      final outcome = await notifierOf(c).saveParts(localeTag: 'en');

      expect(exported(exporter), [
        [12, 72],
        [72, 125],
      ]);
      final all = await repo.getAllLocalRecordings();
      expect(
        [
          for (final r in all)
            (
              r.id,
              r.description,
              r.storytellerId,
              r.genreId,
              r.subcategoryId,
              r.registerId,
            ),
        ],
        unorderedEquals([
          ('c0', 'By the river', 'teller-1', 'g0', 'sub0', 'reg0'),
          ('c1', 'By the river', 'teller-1', 'g1', 'sub1', 'reg1'),
        ]),
      );
      expect((await engine.rowWhenStopped)?.id, recordingId);
      expect(await repo.owedRemovalsOf('ana'), [
        const OwedRemoval(serverId: 'srv-1', userId: 'ana'),
      ]);
      expect((outcome as TrimSaveSucceeded).keptCount, 2);
      expect(original.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
      expect([
        for (final f in Directory('${docs.path}/.trash').listSync())
          f.path.split('/').last.replaceFirst(RegExp(r'^\d+_'), ''),
      ], unorderedEquals(['in.m4a', 'in.m4a.json']));
    });

    test('saved as parts, an original that cannot be moved to the trash still '
        'ends as a success, so the parts screen shows no error', () async {
      final docs = Directory.systemTemp.createTempSync('parts_no_trash_');
      addTearDown(() => docs.deleteSync(recursive: true));
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'no-documents'),
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final original = File('${docs.path}/in.m4a')..writeAsBytesSync([1, 2]);
      await seed(localFilePath: original.path);
      final c = makeContainer(
        exporter: _ExporterSpy.writing(),
        useRealSplitPersister: true,
      );
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..completeLoad(totalDuration: const Duration(minutes: 3))
        ..divideAt(const Duration(seconds: 90));

      final outcome = await notifierOf(c).saveParts(localeTag: 'en');

      expect((outcome as TrimSaveSucceeded).keptCount, 2);
      expect(original.existsSync(), isTrue);
    });

    test('saved as parts, a stretch taken out stays inside its part', () async {
      await seed();
      final exporter = _ExporterSpy.writing();
      final c = makeContainer(exporter: exporter, useRealSplitPersister: true);
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..completeLoad(totalDuration: const Duration(minutes: 3))
        ..divideAt(const Duration(seconds: 90))
        ..confirmExcludedRange(startFraction: 30 / 180, endFraction: 50 / 180);

      await notifierOf(c).saveParts(localeTag: 'en');

      expect(exported(exporter), [
        [
          0,
          90,
          [30, 50],
        ],
        [90, 180],
      ]);
      expect(await repo.getAllLocalRecordings(), hasLength(2));
    });

    test('saved as parts, a stretch across a division leaves each part, and '
        'a part left with no audio is not saved', () async {
      await seed();
      final exporter = _ExporterSpy.writing();
      final c = makeContainer(exporter: exporter, useRealSplitPersister: true);
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..completeLoad(totalDuration: const Duration(minutes: 3))
        ..divideAt(const Duration(seconds: 60))
        ..divideAt(const Duration(seconds: 70))
        ..confirmExcludedRange(startFraction: 55 / 180, endFraction: 75 / 180);

      await notifierOf(c).saveParts(localeTag: 'en');

      expect(exported(exporter), [
        [0, 55],
        [75, 180],
      ]);
      expect(await repo.getAllLocalRecordings(), hasLength(2));
    });

    Future<(ProviderContainer, _ExporterSpy)> dividedAt60And(
      double second,
    ) async {
      await seed();
      final exporter = _ExporterSpy.writing();
      final c = makeContainer(exporter: exporter, useRealSplitPersister: true);
      await notifierOf(c).load(isWeb: false);
      notifierOf(c)
        ..completeLoad(totalDuration: const Duration(minutes: 3))
        ..divideAt(const Duration(seconds: 60))
        ..divideAt(const Duration(seconds: 120))
        ..confirmExcludedRange(
          startFraction: second / 180,
          endFraction: 120 / 180,
        );
      return (c, exporter);
    }

    test('saved as parts, a part with under a second left is taken out and '
        'becomes no recording', () async {
      final (c, exporter) = await dividedAt60And(60.4);

      expect(
        [for (final p in stateOf(c).divisionParts) p.out],
        [false, true, false],
      );
      await notifierOf(c).saveParts(localeTag: 'en');

      expect(exported(exporter), [
        [0, 60],
        [120, 180],
      ]);
      expect(await repo.getAllLocalRecordings(), hasLength(2));
    });

    test('saved as parts, a part of exactly one second is saved', () async {
      final (c, exporter) = await dividedAt60And(61);

      await notifierOf(c).saveParts(localeTag: 'en');

      expect(exported(exporter), [
        [0, 60],
        [60, 61],
        [120, 180],
      ]);
    });

    test('a stretch that would leave every part under a second is refused, '
        'and a recording not divided keeps today\'s rule', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(minutes: 3));
      expect(
        notifierOf(
          c,
        ).confirmExcludedRange(startFraction: 0.5 / 180, endFraction: 1),
        isTrue,
      );
      notifierOf(c)
        ..bringBack(stateOf(c).takenOut.single)
        ..divideAt(const Duration(seconds: 60))
        ..divideAt(const Duration(milliseconds: 60900))
        ..confirmExcludedRange(startFraction: 0.5 / 180, endFraction: 60 / 180);

      expect(
        notifierOf(c).confirmExcludedRange(
          startFraction: 60.9 / 180,
          endFraction: 179.5 / 180,
        ),
        isFalse,
      );
      expect(
        [for (final p in stateOf(c).divisionParts) p.out],
        [true, true, false],
      );
    });

    test('aborts when there is nothing to save', () async {
      await seed();
      final c = makeContainer();
      await notifierOf(c).load(isWeb: false);
      notifierOf(c).completeLoad(totalDuration: const Duration(seconds: 10));
      // No edits -> canSave is false.
      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: false, localeTag: 'en');
      expect(outcome, isA<TrimSaveAborted>());
    });

    test('a failed export surfaces a failure and resets isSaving', () async {
      await seed();
      final c = makeContainer(exporter: _ExporterSpy.throwing());
      await prepareEditableState(c);

      final outcome = await notifierOf(
        c,
      ).saveSplit(isWeb: false, localeTag: 'en');

      expect(outcome, isA<TrimSaveFailed>());
      expect(stateOf(c).isSaving, isFalse);
    });
  });
}
