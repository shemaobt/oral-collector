import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/home/presentation/widgets/latest_recordings.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/domain/entities/review_flag.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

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

LocalRecordingEntity _sent(List<ReviewFlag> flags) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: 'g',
  title: 'Story',
  durationSeconds: 192,
  fileSizeBytes: 1,
  format: 'm4a',
  localFilePath: '/tmp/r-1.m4a',
  uploadStatus: 'uploaded',
  serverId: 's-1',
  cleaningStatus: 'none',
  recordedAt: DateTime.now(),
  createdAt: DateTime.now(),
  retryCount: 0,
  uploadedBytes: 0,
  reviewFlags: flags,
);

Future<void> _loadGeist() async {
  final bytes = File('assets/fonts/Geist-Medium.ttf').readAsBytesSync();
  await (FontLoader(
    'Geist',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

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
  setUpAll(_loadGeist);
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
    double scale = 1,
  }) => pumpAtTextScale(
    tester,
    scale: scale,
    locale: const Locale('pt'),
    theme: AppTheme.lightTheme,
    overrides: [
      syncNotifierProvider.overrideWith(() => _Uploading(uploadingId)),
    ],
    child: LatestRecordings(
      recordings: [(recording: _sent(flags), storytellerName: teller)],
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
}
