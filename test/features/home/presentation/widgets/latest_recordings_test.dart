import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/home/presentation/widgets/latest_recordings.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';
import 'package:oral_collector/shared/utils/format.dart';
import 'package:oral_collector/shared/widgets/upload_status_badge.dart';

import '../../../../support/geist.dart';
import '../../../../support/text_scale.dart';

class _Uploading extends SyncNotifier {
  _Uploading(this._id);

  final String? _id;

  @override
  SyncState build() =>
      SyncState(isOnline: true, uploadingId: _id, syncProgress: 42);
}

const _teller = 'Dona Iraci Albuquerque da Conceição Ferreira';

const _missingTeller = ReviewFlag(code: 'missing_storyteller', origin: 'auto');

LocalRecordingEntity _sent(
  List<ReviewFlag> flags, {
  double seconds = 192,
  Duration age = Duration.zero,
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  title: 'Story',
  durationSeconds: seconds,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-1.m4a',
  uploadStatus: 'uploaded',
  serverId: 's-1',
  cleaningStatus: 'none',
  recordedAt: DateTime.now().subtract(age),
  createdAt: DateTime.now(),
  retryCount: 0,
  uploadedBytes: 0,
  reviewFlags: flags,
);

LocalRecordingEntity _parked({String? description}) => LocalRecordingEntity(
  id: 'r-2',
  projectId: 'p',
  genreId: 'g',
  title: 'Imported',
  description: description,
  durationSeconds: 192,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-2.m4a',
  uploadStatus: 'failed_description',
  cleaningStatus: 'none',
  recordedAt: DateTime.now(),
  createdAt: DateTime.now(),
  retryCount: 0,
  uploadedBytes: 0,
);

RenderParagraph _line(WidgetTester tester, String fragment) =>
    tester.renderObject(find.textContaining(fragment));

bool _shows(WidgetTester tester, String fragment) {
  final line = _line(tester, fragment);
  final last = line.getPositionForOffset(
    Offset(line.size.width, line.size.height / 2),
  );
  final text = line.text.toPlainText();
  return last.offset >= text.indexOf(fragment) + fragment.length;
}

void main() {
  setUpAll(loadGeist);
  final pt = AppLocalizationsPt();

  final states = <(String, List<ReviewFlag>, String?, String)>[
    (
      'a resend in flight wins over a missing detail',
      [_missingTeller],
      'r-1',
      pt.sendState_sendingPercent(42),
    ),
    (
      'sent with a missing detail asks for it',
      [_missingTeller],
      null,
      pt.sendState_missingDetails,
    ),
    ('sent and complete shows the check', [], null, pt.sendState_sent),
  ];

  Future<void> pump(
    WidgetTester tester,
    List<ReviewFlag> flags,
    String? uploadingId, {
    String? teller,
    Set<String> stopped = const {},
    double scale = 1,
    Size size = kPhoneSize,
    double seconds = 192,
    Duration age = Duration.zero,
  }) => pumpAtTextScale(
    tester,
    scale: scale,
    size: size,
    locale: const Locale('pt'),
    theme: AppTheme.lightTheme,
    overrides: [
      syncNotifierProvider.overrideWith(() => _Uploading(uploadingId)),
      stoppedSendServerIdsProvider.overrideWithValue(stopped),
    ],
    child: LatestRecordings(
      recordings: [
        (
          recording: _sent(flags, seconds: seconds, age: age),
          storytellerName: teller,
        ),
      ],
      genres: const [],
      onOpen: (_) {},
      onSeeAll: () {},
    ),
  );

  for (final (name, flags, uploadingId, label) in states) {
    testWidgets('the row\'s state: $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, flags, uploadingId);

      expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
      semantics.dispose();
    });
  }

  for (final (name, description, label) in [
    (
      'with no description yet is «Falta ficha»',
      null,
      pt.sendState_missingDetails,
    ),
    (
      'with a description too short asks the person',
      'Short',
      pt.sendState_needsYou,
    ),
  ]) {
    testWidgets('a take parked for its description $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAtTextScale(
        tester,
        locale: const Locale('pt'),
        theme: AppTheme.lightTheme,
        overrides: [
          syncNotifierProvider.overrideWith(() => _Uploading(null)),
          stoppedSendServerIdsProvider.overrideWithValue(const {}),
        ],
        child: LatestRecordings(
          recordings: [
            (
              recording: _parked(description: description),
              storytellerName: null,
            ),
          ],
          genres: const [],
          onOpen: (_) {},
          onSeeAll: () {},
        ),
      );

      expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('a send that stopped asks for the person, not «Enviando»', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const [], null, stopped: {'s-1'});

    expect(
      find.bySemanticsLabel(RegExp(pt.sendState_needsYou)),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp(pt.sendState_sending)), findsNothing);
    semantics.dispose();
  });

  final five = [
    for (var i = 1; i <= 5; i++)
      (
        recording: _sent(const []).copyWith(title: 'Story $i'),
        storytellerName: null,
      ),
  ];
  List<bool> shown() => [
    for (var i = 1; i <= 5; i++) find.text('Story $i').evaluate().isNotEmpty,
  ];

  testWidgets('of five held, the phone lists the latest three', (tester) async {
    await pumpAtTextScale(
      tester,
      locale: const Locale('pt'),
      theme: AppTheme.lightTheme,
      overrides: [syncNotifierProvider.overrideWith(() => _Uploading(null))],
      child: LatestRecordings(
        recordings: five,
        genres: const [],
        onOpen: (_) {},
        onSeeAll: () {},
      ),
    );

    expect(shown(), [true, true, true, false, false]);
  });

  testWidgets('of five held, the wide table lists all five', (tester) async {
    await pumpAtTextScale(
      tester,
      size: const Size(1280, 900),
      locale: const Locale('pt'),
      theme: AppTheme.lightTheme,
      overrides: [syncNotifierProvider.overrideWith(() => _Uploading(null))],
      child: LatestTable(
        recordings: five,
        genres: const [],
        onOpen: (_) {},
        onSeeAll: () {},
      ),
    );

    expect(shown(), [true, true, true, true, true]);
  });

  testWidgets('the meta reads the length and the when', (tester) async {
    await pump(tester, const [], null);

    expect(find.text('3:12 · ${pt.when_now}'), findsOneWidget);
  });

  testWidgets('at 390 px the name gives way before the length and the when', (
    tester,
  ) async {
    await pump(tester, [_missingTeller], null, teller: _teller);

    expectNoOverflow(tester);
    expect(_line(tester, _teller).didExceedMaxLines, isTrue);
    expect(_line(tester, '3:12').didExceedMaxLines, isFalse);
  });

  testWidgets('at 390 px and 2.0x the state and the length stay and the '
      'reader hears the whole row', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, [_missingTeller], null, teller: _teller, scale: 2);

    expectNoOverflow(tester);
    expect(_line(tester, pt.sendState_missingDetails).didExceedMaxLines, false);
    expect(_shows(tester, '3:12'), isTrue);
    final row = RegExp(
      '$_teller.*3:12 · ${pt.when_now}.*${pt.sendState_missingDetails}',
      dotAll: true,
    );
    expect(find.bySemanticsLabel(row), findsOneWidget);
    semantics.dispose();
  });

  const small = Size(360, 640);
  final figures = ' · 3:12 · ${pt.when_now}';

  testWidgets('at 360 dp a sending row cuts the name and keeps « · » and '
      'the figures', (tester) async {
    await pump(tester, const [], 'r-1', teller: _teller, size: small);

    expectNoOverflow(tester);
    expect(_line(tester, _teller).didExceedMaxLines, isTrue);
    expect(_shows(tester, figures), isTrue);
  });

  testWidgets('at 360 dp a short name shows the whole line', (tester) async {
    await pump(tester, const [], 'r-1', teller: 'Dona Iraci', size: small);

    expect(find.text('Dona Iraci'), findsOneWidget);
    expect(find.text(figures), findsOneWidget);
    expect(_line(tester, 'Dona Iraci').didExceedMaxLines, isFalse);
  });

  testWidgets('at 360 dp and 2.0x only the name is cut', (tester) async {
    await pump(tester, const [], 'r-1', teller: _teller, size: small, scale: 2);

    expectNoOverflow(tester);
    expect(_shows(tester, '3:12 · ${pt.when_now}'), isTrue);
  });

  bool oneLine(WidgetTester tester, String fragment) {
    final line = _line(tester, fragment);
    final length = line.text.toPlainText().length;
    final boxes = line.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
    );
    return boxes.map((box) => box.top).toSet().length == 1;
  }

  final longFigures = [
    ('0:07 recorded 18 min ago', 7.0, const Duration(minutes: 18), 2.0),
    ('1:02:05 recorded long ago', 3725.0, const Duration(days: 60), 1.5),
  ];

  for (final (name, seconds, age, scale) in longFigures) {
    testWidgets('at 360 dp and ${scale}x with a tick, $name: the name keeps '
        'three letters and the figures are on one line', (tester) async {
      await pump(
        tester,
        const [],
        null,
        teller: _teller,
        size: small,
        scale: scale,
        seconds: seconds,
        age: age,
      );

      expectNoOverflow(tester);
      expect(_shows(tester, 'Don'), isTrue);
      final figures = formatLength(seconds);
      expect(oneLine(tester, figures), isTrue);
      expect(_shows(tester, figures), isTrue);
      expect(
        tester.getTopRight(find.byType(UploadStatusBadge)).dx,
        greaterThan(300),
      );
    });
  }

  final written = [
    ('Falta ficha', [_missingTeller], null, pt.sendState_missingDetails),
    (
      'Enviando 42%',
      const <ReviewFlag>[],
      'r-1',
      pt.sendState_sendingPercent(42),
    ),
  ];

  for (final (name, flags, uploadingId, label) in written) {
    for (final scale in [1.5, 2.0]) {
      testWidgets('at 360 dp and ${scale}x «$name» goes under the figures, '
          'which stay on one line', (tester) async {
        await pump(
          tester,
          flags,
          uploadingId,
          teller: 'Dona Iraci',
          size: small,
          scale: scale,
          seconds: 3725,
          age: const Duration(days: 60),
        );

        expectNoOverflow(tester);
        final figures = formatLength(3725);
        expect(oneLine(tester, figures), isTrue);
        expect(
          tester.getTopLeft(find.text(label)).dy,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.textContaining(figures)).dy,
          ),
        );
      });
    }

    for (final width in [360.0, 390.0]) {
      testWidgets('at 1.0 and $width dp «$name» stays beside the text', (
        tester,
      ) async {
        await pump(
          tester,
          flags,
          uploadingId,
          teller: 'Dona Iraci',
          size: Size(width, 640),
        );

        expect(
          tester.getTopLeft(find.text(label)).dy,
          lessThan(tester.getBottomLeft(find.text('Dona Iraci')).dy),
        );
      });
    }
  }
}
