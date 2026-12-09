/// The banner that offers to finish a browser upload that was cut short
/// (ENG-427).
///
/// What a person lives through is the only thing asserted here: they press
/// Resume, and either the app gets on with it or it asks them for the file.
/// Nothing below looks at how the banner decides, which localization key it
/// picked, or in what order it called things — another implementation with the
/// same behaviour keeps these green.
///
/// The storage is `idb_shim`'s in-memory factory behind the real
/// [WebFileStore], the same complete implementation of the IndexedDB API the
/// browser exposes, running on the plain Dart VM. The only stand-in is the file
/// chooser: it is a browser boundary that cannot exist on the VM, and even it
/// is observed by "was it opened", never by what it returned.
///
/// Two things about the harness are load-bearing:
///
/// * The binding is the **live** one. Under the default binding a widget test
///   runs on a fake clock, and IndexedDB — through `idb_shim`, through sembast
///   — never completes a single transaction there, no matter how many frames
///   are pumped. Swapping the store for a map would make the tests pass and
///   stop them from proving anything about the real one, so the clock moved
///   instead of the storage.
/// * Nothing waits with `pumpAndSettle`. The resume button holds a
///   `CircularProgressIndicator` while it works, and that animation never
///   settles; [pumpUntil] waits for the thing the test is actually about.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:idb_shim/idb_client_memory.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/database/database_provider.dart';
import 'package:oral_collector/core/errors/app_exception.dart' as errors;
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/platform/file_source.dart';
import 'package:oral_collector/core/platform/web_file_store.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/data/repositories/local_recording_repository.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_session_repository.dart';
import 'package:oral_collector/features/recording/data/services/direct_recording_uploader.dart';
import 'package:oral_collector/features/recording/data/services/recovery_coordinator.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recordings_list_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/pending_web_uploads_banner.dart';
import 'package:oral_collector/features/sync/data/services/resumable_upload_service.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/hand_cut_rect.dart';

import '../../../../support/signed_in.dart';
import '../../../../support/sync_engine_api.dart';

/// Records what it was handed to upload and answers success or failure on
/// command. It never reads the source, so a test can tell "the upload happened"
/// apart from "the bytes were readable" only through what it kept.
class _SpyUploadService extends Fake implements ResumableUploadService {
  final uploaded = <FileSource>[];
  Completer<void>? held;
  bool fails = false;
  Exception? throws;

  @override
  Future<ResumableUploadResult> uploadFromSource({
    required String recordingId,
    required String serverId,
    required FileSource source,
    required String format,
    void Function(int bytesSent, int totalBytes)? onProgress,
  }) async {
    uploaded.add(source);
    await held?.future;
    if (throws != null) throw throws!;
    if (fails) {
      return const ResumableUploadResult(success: false, error: 'offline');
    }
    return const ResumableUploadResult(success: true);
  }
}

class _Storage extends Mock implements FlutterSecureStorage {}

class _NoGenres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

class _InProject extends ProjectNotifier {
  @override
  ProjectState build() => const ProjectState(
    activeProject: Project(id: 'proj-1', name: 'P', languageId: 'pt'),
  );
}

/// The list refetch the banner kicks off after a successful resume is not what
/// these tests are about; this keeps it from reaching the network.
class _StubRecordingsList extends RecordingsListNotifier {
  @override
  RecordingsListState build() => const RecordingsListState(isLoading: false);

  @override
  Future<void> fetchRecordings() async {}
}

/// Pumps frames until [done] answers true, or gives up. Waiting on a condition
/// rather than on quiescence is what lets a spinning button coexist with a test
/// that has something definite to wait for.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration limit = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(limit);
  while (!done() && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

List<Object> stillStopped(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(PendingWebUploadsBanner)),
).read(stoppedWebSendsProvider);

Set<String> tableSigns(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(PendingWebUploadsBanner)),
).read(stoppedSendServerIdsProvider);

int rowCount(WidgetTester tester) =>
    find.text('Descartar').hitTestable().evaluate().length;

class _NoHold implements WebSendsHolder {
  @override
  void hold(String id) {}

  @override
  void release(String id) {}
}

void main() {
  LiveTestWidgetsFlutterBinding.ensureInitialized();

  late WebFileStore browserStorage;
  late AppDatabase db;
  late LocalRecordingRepository repo;
  late _SpyUploadService upload;
  late List<String> requests;

  /// How many times the file chooser was opened, and what it answers when it
  /// is. Null answers the way a person who cancels the dialog does.
  late int pickerOpened;
  late FileSource? pickedFile;
  late bool deletesFail;

  setUp(() {
    browserStorage = WebFileStore(newIdbFactoryMemory());
    db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    repo = LocalRecordingRepository(db);
    upload = _SpyUploadService();
    requests = [];
    pickerOpened = 0;
    pickedFile = null;
    deletesFail = false;
  });

  Uint8List recordedBytes(int length) =>
      Uint8List.fromList(List.generate(length, (i) => (i * 7) % 251));

  String recordingKey(int seed) =>
      'web_record_${DateTime.utc(2026, 8, 19).millisecondsSinceEpoch + seed}.webm';

  Future<void> pendingRow({
    required String id,
    required String localFilePath,
    required int fileSizeBytes,
    String? serverId = 'srv-1',
    String title = 'Uma gravação longa',
    DateTime? createdAt,
    String owner = 'A',
    String format = 'webm',
    int uploadedBytes = 0,
  }) => db
      .into(db.localRecordings)
      .insert(
        LocalRecordingsCompanion.insert(
          id: id,
          projectId: 'proj-1',
          genreId: 'genre-1',
          title: Value(title),
          fileSizeBytes: Value(fileSizeBytes),
          uploadedBytes: Value(uploadedBytes),
          durationSeconds: const Value(305),
          format: Value(format),
          localFilePath: localFilePath,
          uploadStatus: const Value('web_uploading'),
          serverId: Value(serverId),
          userId: Value(owner),
          recordedAt: DateTime.utc(2026, 8, 19, 10),
          createdAt: Value(createdAt ?? DateTime.utc(2026, 8, 19, 10)),
        ),
      );

  Future<void> pumpBanner(
    WidgetTester tester, {
    double? width,
    double textScale = 1,
  }) async {
    if (width != null) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
    }
    final storage = _Storage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'token');
    final auth = AuthenticatedClient(
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'id': request.url.pathSegments.last,
              'project_id': 'proj-1',
              'genre_id': 'genre-1',
              'duration_seconds': 305,
              'file_size_bytes': 4096,
              'format': 'webm',
              'upload_status': 'uploading',
              'cleaning_status': 'none',
              'recorded_at': '2026-08-19T10:00:00Z',
            }),
            deletesFail ? 503 : 200,
          );
        }
        return http.Response('{}', deletesFail ? 503 : 200);
      }),
      storage: storage,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isWebPlatformProvider.overrideWithValue(true),
          appDatabaseProvider.overrideWithValue(db),
          localRecordingRepositoryProvider.overrideWithValue(repo),
          recordingSessionRepositoryProvider.overrideWithValue(
            RecordingSessionRepository(db),
          ),
          resumableUploadServiceProvider.overrideWithValue(upload),
          directRecordingUploaderProvider.overrideWith(
            (_) => DirectRecordingUploader(
              busy: _NoHold(),
              client: auth,
              recordingApi: apiRepoFor(auth),
              resumableUploadService: upload,
              recordingRepo: repo,
            ),
          ),
          recordingApiRepositoryProvider.overrideWithValue(apiRepoFor(auth)),
          projectNotifierProvider.overrideWith(_InProject.new),
          genreNotifierProvider.overrideWith(_NoGenres.new),
          storytellerNamesProvider.overrideWith((ref) => const {}),
          fileExistsProvider.overrideWithValue(browserStorage.exists),
          readFileBytesProvider.overrideWithValue(browserStorage.read),
          deleteFileProvider.overrideWithValue(browserStorage.delete),
          audioFilePickerProvider.overrideWithValue(({
            required List<String> allowedExtensions,
          }) async {
            pickerOpened++;
            return pickedFile;
          }),
          recordingsListNotifierProvider.overrideWith(_StubRecordingsList.new),
          signedInAs('A'),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              children: const [
                PendingWebUploadsBanner(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await pumpUntil(tester, () => rowCount(tester) > 0);
  }

  Future<void> tapContinue(
    WidgetTester tester, {
    String word = 'Continuar',
  }) async {
    await tester.tap(find.text(word).first);
    await tester.pump();
    await pumpUntil(
      tester,
      () => find.textContaining('Enviando').evaluate().isEmpty,
    );
  }

  Future<void> noticeReady(WidgetTester tester) async {
    await pumpUntil(tester, () => find.text('Desfazer').evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> closeNotice(WidgetTester tester) async {
    await tester.fling(
      find.text('Gravação descartada'),
      const Offset(0, 300),
      1000,
    );
    await pumpUntil(
      tester,
      () => find.text('Gravação descartada').evaluate().isEmpty,
    );
  }

  testWidgets('shows only the signed-in person\'s uploads', (tester) async {
    await pendingRow(
      id: 'a',
      localFilePath: '',
      fileSizeBytes: 1,
      title: 'Ana',
    );
    await pendingRow(
      id: 'b',
      localFilePath: '',
      fileSizeBytes: 1,
      serverId: 'srv-2',
      title: 'Bia',
      owner: 'B',
    );

    await pumpBanner(tester);

    expect(rowCount(tester), 1);
    expect(find.textContaining('Ana'), findsOneWidget);
  });

  testWidgets(
    '«Continuar» sends the stored audio without asking for the file',
    (tester) async {
      final key = recordingKey(1);
      final bytes = recordedBytes(4096);
      await browserStorage.write(key, bytes);
      await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);

      await pumpBanner(tester);
      await tapContinue(tester);

      expect(pickerOpened, 0);
      expect(upload.uploaded, hasLength(1));
    },
  );

  testWidgets(
    '«Continuar» to its end takes the take out of para salvar with its audio',
    (tester) async {
      final key = recordingKey(1);
      await browserStorage.write(key, recordedBytes(4096));
      await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
      final sessions = RecordingSessionRepository(db);
      await sessions.insertSession(
        RecordingSessionsCompanion.insert(
          id: 'sess-1',
          userId: const Value('A'),
          projectId: 'proj-1',
          genreId: 'genre-1',
          startedAt: DateTime.utc(2026, 8, 19),
          status: const Value('crashed'),
          finalizedAudioPath: Value(key),
        ),
      );
      await pumpBanner(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PendingWebUploadsBanner)),
      );
      await tester.runAsync(
        () => container.read(recoveryCoordinatorProvider).refresh(),
      );
      expect(container.read(interruptedSessionsProvider), isEmpty);

      await tapContinue(tester);
      await tester.runAsync(
        () => container.read(recoveryCoordinatorProvider).refresh(),
      );

      expect(await repo.getPendingWebUploads(), isEmpty);
      expect(await browserStorage.exists(key), isFalse);
      expect(container.read(interruptedSessionsProvider), isEmpty);
      expect((await sessions.getById('sess-1'))!.status, isNot('crashed'));
    },
  );

  testWidgets('«Continuar» sends a stored m4a recording as audio/mp4', (
    tester,
  ) async {
    const key = 'web_record_1.m4a';
    await browserStorage.write(key, recordedBytes(4096));
    await pendingRow(
      id: 'rec-1',
      localFilePath: key,
      fileSizeBytes: 4096,
      format: 'm4a',
    );

    await pumpBanner(tester);
    await tapContinue(tester);

    expect(upload.uploaded.single.mimeType, 'audio/mp4');
  });

  testWidgets(
    '«Escolher o arquivo» asks for the file when the row carries no address',
    (tester) async {
      await pendingRow(id: 'rec-1', localFilePath: '', fileSizeBytes: 4096);
      pickedFile = FileSource.fromBytes(
        recordedBytes(4096),
        name: 'gravacao.webm',
        mimeType: 'audio/webm',
      );

      await pumpBanner(tester);
      await tapContinue(tester, word: 'Escolher o arquivo');

      expect(pickerOpened, 1);
      expect(upload.uploaded, hasLength(1));
    },
  );

  testWidgets('«Escolher o arquivo» refuses another file and keeps the row', (
    tester,
  ) async {
    await pendingRow(id: 'rec-1', localFilePath: '', fileSizeBytes: 4096);
    pickedFile = FileSource.fromBytes(
      recordedBytes(2048),
      name: 'outra-gravacao.webm',
      mimeType: 'audio/webm',
    );

    await pumpBanner(tester);
    await tapContinue(tester, word: 'Escolher o arquivo');

    expect(pickerOpened, 1);
    expect(upload.uploaded, isEmpty);
    expect(await repo.getPendingWebUploads(), hasLength(1));
    expect(
      find.text(
        'Esse não é o mesmo arquivo. Escolha o que você estava enviando.',
      ),
      findsOneWidget,
    );
    expect(rowCount(tester), 1);
  });

  testWidgets(
    '«Escolher o arquivo» asks for the file when the address finds no bytes',
    (tester) async {
      // A row written before the address was real carries an invented name, and a
      // recording the 24-hour sweep already collected leaves a real key with
      // nothing under it. Neither is an error: both are "ask for the file".
      await pendingRow(
        id: 'rec-1',
        localFilePath: 'web_import_1755600000000_srv-1',
        fileSizeBytes: 4096,
      );
      pickedFile = FileSource.fromBytes(
        recordedBytes(4096),
        name: 'gravacao.webm',
        mimeType: 'audio/webm',
      );

      await pumpBanner(tester);
      await tapContinue(tester, word: 'Escolher o arquivo');

      expect(pickerOpened, 1);
      expect(upload.uploaded, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('says where the send stopped when the audio is still here, '
      'and asks for the file again when it is not', (tester) async {
    final key = recordingKey(2);
    await browserStorage.write(key, recordedBytes(4096));
    await pendingRow(
      id: 'rec-stored',
      localFilePath: key,
      fileSizeBytes: 4096,
      uploadedBytes: 1721,
      title: 'Canto de roda',
      createdAt: DateTime.utc(2026, 8, 19, 10),
    );
    await pendingRow(
      id: 'rec-no-address',
      localFilePath: '',
      fileSizeBytes: 4096,
      title: 'Cantiga',
      createdAt: DateTime.utc(2026, 8, 19, 11),
    );
    await pendingRow(
      id: 'rec-dead-address',
      localFilePath: 'web_import_1755600000000_srv-1',
      fileSizeBytes: 4096,
      title: 'Reza',
      createdAt: DateTime.utc(2026, 8, 19, 12),
    );

    await pumpBanner(tester);
    await pumpUntil(tester, () => rowCount(tester) == 3);

    expect(find.text('Precisa de você'), findsOneWidget);
    expect(find.text('Canto de roda'), findsOneWidget);
    expect(find.textContaining('5:05 · o envio parou em 42%'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    for (final name in ['Cantiga', 'Reza']) {
      expect(
        find.text(
          '$name · 5:05. Escolha de novo o mesmo arquivo para continuar.',
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Escolher o arquivo'), findsNWidgets(2));
  });

  testWidgets('a send without a name is called by when it was recorded', (
    tester,
  ) async {
    await pendingRow(
      id: 'rec-1',
      localFilePath: '',
      fileSizeBytes: 4096,
      title: '',
    );

    await pumpBanner(tester);

    expect(
      find.textContaining(RegExp(r'^\S.* · 5:05\. Escolha de novo')),
      findsOneWidget,
    );
  });

  testWidgets('a send being continued here cannot be continued again', (
    tester,
  ) async {
    final key = recordingKey(4);
    await browserStorage.write(key, recordedBytes(4096));
    await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
    upload.held = Completer<void>();

    await pumpBanner(tester);
    await tester.tap(find.text('Continuar'));
    await pumpUntil(tester, () => upload.uploaded.isNotEmpty);
    await tester.pump();

    expect(find.text('Enviando 0%'), findsOneWidget);
    expect(find.textContaining('parou'), findsNothing);
    expect(find.text('Continuar'), findsNothing);
    expect(find.text('Descartar'), findsNothing);
    expect(stillStopped(tester), isEmpty);
    expect(tableSigns(tester), isEmpty);

    upload.held!.complete();
    await pumpUntil(
      tester,
      () => find.text('Precisa de você').evaluate().isEmpty,
    );
    expect(upload.uploaded, hasLength(1));
  });

  testWidgets('a send redone that fails says it stopped again, and the table '
      'has the sign again', (tester) async {
    final key = recordingKey(8);
    await browserStorage.write(key, recordedBytes(4096));
    await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
    upload.fails = true;

    await pumpBanner(tester);
    await tester.tap(find.text('Continuar'));
    await pumpUntil(tester, () => upload.uploaded.isNotEmpty);
    await pumpUntil(tester, () => find.text('Continuar').evaluate().isNotEmpty);

    expect(find.text('Não deu para enviar. Tente de novo.'), findsOneWidget);
    expect(find.textContaining('o envio parou em 0%'), findsOneWidget);
    expect(tableSigns(tester), {'srv-1'});
  });

  Color noticeFill(WidgetTester tester, String sentence) {
    final paint = tester.widget<CustomPaint>(
      find
          .ancestor(
            of: find.text(sentence),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is HandCutRectPainter,
            ),
          )
          .first,
    );
    return (paint.painter! as HandCutRectPainter).fill;
  }

  final continueFailures = <String, (Exception, String)>{
    'a failure with no sentence of its own': (
      const errors.ValidationException(),
      'Não deu para enviar. Tente de novo.',
    ),
    'a server failure': (
      const errors.ServerException(statusCode: 500),
      'Não deu para enviar. Tente de novo.',
    ),
    'a timeout of dart:async': (
      TimeoutException('x'),
      'A solicitação expirou. Verifique sua conexão e tente novamente.',
    ),
    'no connection': (
      const errors.NetworkException(),
      'Não foi possível acessar o servidor. Verifique sua conexão com a '
          'internet e tente novamente.',
    ),
  };
  for (final entry in continueFailures.entries) {
    testWidgets('«Continuar» failing with ${entry.key} says '
        '«${entry.value.$2}», the send stays stopped and can be continued '
        'again', (tester) async {
      final key = recordingKey(8);
      await browserStorage.write(key, recordedBytes(4096));
      await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
      upload.throws = entry.value.$1;

      await pumpBanner(tester);
      await tester.tap(find.text('Continuar'));
      await pumpUntil(
        tester,
        () => find.text(entry.value.$2).evaluate().isNotEmpty,
      );

      expect(find.text(entry.value.$2), findsOneWidget);
      if (entry.value.$2.startsWith('Não deu')) {
        expect(noticeFill(tester, entry.value.$2), AppColors.light.error);
      }
      await pumpUntil(
        tester,
        () => find.text('Continuar').evaluate().isNotEmpty,
      );
      expect(find.textContaining('o envio parou em 0%'), findsOneWidget);
      expect(tableSigns(tester), {'srv-1'});
    });
  }

  for (final width in [320.0, 390.0, 1280.0]) {
    testWidgets('at $width px and 2.0x text every action of a stopped send '
        'can be reached', (tester) async {
      final key = recordingKey(7);
      await browserStorage.write(key, recordedBytes(4096));
      await pendingRow(
        id: 'rec-stored',
        localFilePath: key,
        fileSizeBytes: 4096,
      );
      await pendingRow(
        id: 'rec-gone',
        localFilePath: '',
        fileSizeBytes: 4096,
        createdAt: DateTime.utc(2026, 8, 19, 11),
      );

      await pumpBanner(tester, width: width, textScale: 2);
      await pumpUntil(tester, () => rowCount(tester) == 2);

      for (final word in ['Descartar', 'Continuar', 'Escolher o arquivo']) {
        for (final action in find.text(word).evaluate()) {
          final rect = tester.getRect(find.byWidget(action.widget));
          expect(rect.left, greaterThanOrEqualTo(0), reason: word);
          expect(rect.right, lessThanOrEqualTo(width), reason: word);
          final label = tester.renderObject<RenderParagraph>(
            find.byWidget(action.widget),
          );
          expect(label.didExceedMaxLines, isFalse, reason: word);
        }
        await tester.ensureVisible(find.text(word).first);
        await tester.pump();
        expect(find.text(word).hitTestable(), findsWidgets, reason: word);
      }
      expect(tester.takeException(), isNull);
    });
  }

  group('Descartar', () {
    late String key;

    setUp(() => key = recordingKey(5));

    Future<void> discardOne(WidgetTester tester, {int rows = 1}) async {
      await browserStorage.write(key, recordedBytes(4096));
      await pendingRow(
        id: 'rec-1',
        localFilePath: key,
        fileSizeBytes: 4096,
        uploadedBytes: 1721,
      );
      await pumpBanner(tester);
      await pumpUntil(tester, () => rowCount(tester) == rows);
      await tester.tap(find.text('Descartar').first);
      await pumpUntil(tester, () => rowCount(tester) == rows - 1);
      await noticeReady(tester);
    }

    testWidgets('one stopped send: the block leaves with the motion and '
        'Desfazer brings it back with the motion', (tester) async {
      await browserStorage.write(key, recordedBytes(4096));
      await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
      await pumpBanner(tester);
      double height() => tester
          .getSize(find.byType(PendingWebUploadsBanner, skipOffstage: false))
          .height;
      final full = height();

      await tester.tap(find.text('Descartar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('Precisa de você'), findsOneWidget);
      expect(height(), greaterThan(0));
      await pumpUntil(tester, () => height() == 0);
      expect(height(), 0);

      await noticeReady(tester);
      await tester.tap(find.text('Desfazer'), warnIfMissed: false);
      await pumpUntil(tester, () => height() > 0);
      expect(height(), lessThan(full));
      await pumpUntil(tester, () => height() == full);
      expect(height(), full);
    });

    testWidgets('1 — the row leaves the block, and the row and the audio stay '
        'in the browser while the notice shows', (tester) async {
      await discardOne(tester);

      expect(find.text('Gravação descartada'), findsOneWidget);
      expect(find.text('Desfazer'), findsOneWidget);
      expect(stillStopped(tester), isEmpty);
      expect(tableSigns(tester), {'srv-1'});
      expect(await repo.getPendingWebUploads(), hasLength(1));
      expect(await browserStorage.exists(key), isTrue);
      expect(requests, isEmpty);
    });

    testWidgets('2 — Desfazer brings the row back unchanged, with its audio', (
      tester,
    ) async {
      await discardOne(tester);

      await tester.tap(find.text('Desfazer'), warnIfMissed: false);
      await pumpUntil(tester, () => rowCount(tester) == 1);
      await pumpUntil(
        tester,
        () => find.text('Gravação descartada').evaluate().isEmpty,
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(rowCount(tester), 1);
      expect(find.text('Uma gravação longa'), findsOneWidget);
      expect(find.textContaining('o envio parou em 42%'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      expect(tableSigns(tester), {'srv-1'});
      expect(await repo.getPendingWebUploads(), hasLength(1));
      expect(await browserStorage.exists(key), isTrue);
      expect(requests, isEmpty);

      upload.held = Completer<void>();
      await tester.tap(find.text('Continuar'));
      await pumpUntil(tester, () => upload.uploaded.isNotEmpty);
      await tester.pump();

      expect(find.text('Enviando 0%'), findsOneWidget);
      expect(tableSigns(tester), isEmpty);
      upload.held!.complete();
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isEmpty,
      );
    });

    testWidgets('3 — when the notice closes the server\'s recording, the row '
        'and the audio leave', (tester) async {
      await discardOne(tester);

      await closeNotice(tester);
      await pumpUntil(tester, () => requests.length > 1);
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isEmpty,
      );

      expect(requests, [
        'GET /api/oc/recordings/srv-1',
        'DELETE /api/oc/recordings/srv-1',
      ]);
      expect(await repo.getPendingWebUploads(), isEmpty);
      expect(await browserStorage.exists(key), isFalse);
    });

    Future<void> keptSession(String status) => db
        .into(db.recordingSessions)
        .insert(
          RecordingSessionsCompanion.insert(
            id: 'sess-1',
            projectId: 'proj-1',
            genreId: 'genre-1',
            startedAt: DateTime.utc(2026, 8, 19, 10),
            userId: const Value('A'),
            status: Value(status),
            finalizedAudioPath: Value(key),
          ),
        );

    Future<List<String>> toSave() async => [
      for (final s in await RecordingSessionRepository(
        db,
      ).findCrashedSessions('A', activeProjectId: 'proj-1'))
        s.id,
    ];

    Future<String?> statusOfKept() async =>
        (await RecordingSessionRepository(db).getById('sess-1'))?.status;

    testWidgets('a kept session of the audio leaves «Para salvar» with the '
        'send, and its audio goes when the notice closes', (tester) async {
      await keptSession('crashed');
      await discardOne(tester);

      expect(stillStopped(tester), isEmpty);
      expect(await toSave(), isEmpty);
      expect(await statusOfKept(), 'discarded');
      expect(await browserStorage.exists(key), isTrue);

      await closeNotice(tester);
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isEmpty,
      );
      await pumpUntil(tester, () => requests.length > 1);
      await tester.pump(const Duration(milliseconds: 500));

      expect(await repo.getPendingWebUploads(), isEmpty);
      expect(await toSave(), isEmpty);
      expect(await browserStorage.exists(key), isFalse);
    });

    testWidgets('Desfazer gives the kept session back with the send, '
        'and nothing is deleted', (tester) async {
      await keptSession('crashed');
      await discardOne(tester);

      await tester.tap(find.text('Desfazer'), warnIfMissed: false);
      await pumpUntil(tester, () => rowCount(tester) == 1);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Continuar'), findsOneWidget);
      expect(await statusOfKept(), 'crashed');
      expect(await toSave(), isEmpty);
      expect(await repo.getPendingWebUploads(), hasLength(1));
      expect(await browserStorage.exists(key), isTrue);
      expect(requests, isEmpty);
    });

    testWidgets('when the server cannot be reached the kept session stays '
        'and the audio too', (tester) async {
      deletesFail = true;
      await keptSession('crashed');
      await discardOne(tester);

      await closeNotice(tester);
      await pumpUntil(tester, () => rowCount(tester) == 1);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Falha ao excluir gravação'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      expect(await toSave(), isEmpty);
      expect(await statusOfKept(), 'crashed');
      expect(await browserStorage.exists(key), isTrue);
    });

    testWidgets('a second Descartar while the first notice shows still lets '
        'the first send go', (tester) async {
      final other = recordingKey(6);
      await browserStorage.write(other, recordedBytes(4096));
      await pendingRow(
        id: 'rec-2',
        localFilePath: other,
        fileSizeBytes: 4096,
        serverId: 'srv-2',
        createdAt: DateTime.utc(2026, 8, 19, 11),
      );
      await discardOne(tester, rows: 2);

      await tester.tap(find.text('Descartar').hitTestable());
      await pumpUntil(tester, () => requests.length > 1);
      await pumpUntil(tester, () => rowCount(tester) == 0);

      expect(requests, [
        'GET /api/oc/recordings/srv-1',
        'DELETE /api/oc/recordings/srv-1',
      ]);
      expect(await browserStorage.exists(key), isFalse);
      expect(await browserStorage.exists(other), isTrue);
    });

    testWidgets('the audio of a recording still to be saved stays in the '
        'browser', (tester) async {
      await db
          .into(db.recordingSessions)
          .insert(
            RecordingSessionsCompanion.insert(
              id: 'sess-1',
              projectId: 'proj-1',
              genreId: 'genre-1',
              startedAt: DateTime.utc(2026, 8, 19, 10),
              userId: const Value('A'),
              status: const Value('completed'),
              finalizedAudioPath: Value(key),
            ),
          );
      await discardOne(tester);

      await closeNotice(tester);
      await pumpUntil(tester, () => requests.length > 1);
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isEmpty,
      );

      expect(requests, [
        'GET /api/oc/recordings/srv-1',
        'DELETE /api/oc/recordings/srv-1',
      ]);
      expect(await repo.getPendingWebUploads(), isEmpty);
      expect(await browserStorage.exists(key), isTrue);
      expect(await RecordingSessionRepository(db).getById('sess-1'), isNotNull);
    });

    testWidgets('when the server cannot be reached nothing leaves and the row '
        'comes back', (tester) async {
      deletesFail = true;
      await discardOne(tester);

      await closeNotice(tester);
      await pumpUntil(tester, () => rowCount(tester) == 1);

      expect(find.text('Falha ao excluir gravação'), findsOneWidget);
      expect(await repo.getPendingWebUploads(), hasLength(1));
      expect(await browserStorage.exists(key), isTrue);

      upload.held = Completer<void>();
      await tester.tap(find.text('Continuar'));
      await pumpUntil(tester, () => upload.uploaded.isNotEmpty);
      await tester.pump();

      expect(find.text('Enviando 0%'), findsOneWidget);
      expect(tableSigns(tester), isEmpty);
      upload.held!.complete();
      await pumpUntil(
        tester,
        () => find.text('Precisa de você').evaluate().isEmpty,
      );
    });
  });

  testWidgets('lets the stored audio go once the upload is through and '
      'confirmed', (tester) async {
    final key = recordingKey(3);
    await browserStorage.write(key, recordedBytes(4096));
    await pendingRow(id: 'rec-1', localFilePath: key, fileSizeBytes: 4096);
    // An answer the chooser could give, so this fails on the bytes that were
    // left behind rather than on an upload that never happened.
    pickedFile = FileSource.fromBytes(
      recordedBytes(4096),
      name: 'gravacao.webm',
      mimeType: 'audio/webm',
    );

    await pumpBanner(tester);
    await tapContinue(tester);

    expect(upload.uploaded, hasLength(1));
    expect(requests, ['POST /api/oc/recordings/srv-1/confirm-upload']);
    expect(await browserStorage.exists(key), isFalse);
    await pumpUntil(
      tester,
      () => find.text('Precisa de você').evaluate().isEmpty,
    );
    expect(rowCount(tester), 0);
  });
}
