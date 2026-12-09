import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_notifier.dart';
import 'package:oral_collector/features/genre/presentation/notifiers/genre_state.dart';
import 'package:oral_collector/features/recording/domain/entities/classification.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/stopped_web_sends_provider.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_row.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';
import 'package:oral_collector/l10n/app_localizations_sw.dart';
import 'package:oral_collector/shared/widgets/upload_status_badge.dart';

import '../../../../support/geist.dart';
import '../../../../support/text_scale.dart';

class _Genres extends GenreNotifier {
  @override
  GenreState build() => const GenreState();
}

class _Idle extends SyncNotifier {
  @override
  SyncState build() => const SyncState();
}

class _Sending extends SyncNotifier {
  @override
  SyncState build() =>
      const SyncState(isOnline: true, uploadingId: 'r-1', syncProgress: 42);
}

const _phone = Size(360, 640);
final _november = DateTime(2026, 11, 27, 10);

LocalRecordingEntity _recording({
  double seconds = 65,
  DateTime? on,
  String status = 'local',
  bool whole = false,
}) => LocalRecordingEntity(
  id: 'r-1',
  projectId: 'p',
  genreId: whole ? 'g' : kUnclassifiedGenreId,
  registerId: whole ? 'r' : '',
  title: 'Story',
  description: whole ? 'A description long enough to count as one.' : null,
  storytellerName: 'Narradora Iraci',
  storytellerId: 's',
  durationSeconds: seconds,
  fileSizeBytes: 1024,
  format: 'm4a',
  cleaningStatus: 'none',
  retryCount: 0,
  uploadedBytes: 0,
  localFilePath: '/r.m4a',
  uploadStatus: status,
  recordedAt: on ?? _november,
  createdAt: DateTime(2026, 1, 1),
);

Future<void> _pump(
  WidgetTester tester,
  LocalRecordingEntity recording, {
  double scale = 1,
  Size size = _phone,
  String locale = 'pt',
  bool sending = false,
}) => pumpAtTextScale(
  tester,
  locale: Locale(locale),
  theme: AppTheme.lightTheme,
  size: size,
  scale: scale,
  overrides: [
    genreNotifierProvider.overrideWith(_Genres.new),
    syncNotifierProvider.overrideWith(sending ? _Sending.new : _Idle.new),
    storytellerNamesProvider.overrideWith((_) async => const {}),
    stoppedSendServerIdsProvider.overrideWithValue(const {}),
  ],
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 30),
    child: RecordingRow(onTap: () {}, recording: recording),
  ),
);

bool _oneLine(WidgetTester tester, Finder finder) {
  final line = tester.renderObject<RenderParagraph>(finder);
  final boxes = line.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: line.text.toPlainText().length),
  );
  return boxes.map((box) => box.top).toSet().length == 1;
}

void main() {
  setUpAll(loadGeist);
  final pt = AppLocalizationsPt();

  final written = [
    ('Falta ficha', pt.sendState_missingDetails, false),
    ('Enviando 42%', pt.sendState_sendingPercent(42), true),
  ];

  for (final (name, label, sending) in written) {
    for (final scale in [1.5, 2.0]) {
      testWidgets('at 360 dp and ${scale}x «$name» goes under the figures, '
          'which stay on one line', (tester) async {
        await _pump(tester, _recording(), scale: scale, sending: sending);

        final figures = find.textContaining('1:05');
        expect(tester.takeException(), isNull);
        expect(_oneLine(tester, figures), isTrue);
        expect(
          tester.getTopLeft(find.text(label)).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(figures).dy),
        );
      });
    }
  }

  testWidgets('at 390 dp and 1.5x «Falta ficha» goes under the figures', (
    tester,
  ) async {
    await _pump(tester, _recording(), scale: 1.5, size: const Size(390, 844));

    expect(_oneLine(tester, find.textContaining('1:05')), isTrue);
    expect(
      tester.getTopLeft(find.text(pt.sendState_missingDetails)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.textContaining('1:05')).dy,
      ),
    );
  });

  testWidgets('a tick stays at the row end beside the figures', (tester) async {
    await _pump(
      tester,
      _recording(seconds: 3725, status: 'uploaded', whole: true),
      scale: 1.5,
    );

    expect(
      tester.getTopLeft(find.byType(UploadStatusBadge)).dy,
      lessThan(tester.getTopLeft(find.textContaining('1:02:05')).dy),
    );
  });

  testWidgets('a state whose figures fit stays beside them', (tester) async {
    await _pump(
      tester,
      _recording(seconds: 192, on: DateTime.now()),
      scale: 1.5,
      size: const Size(390, 844),
      sending: true,
    );

    expect(
      tester.getTopLeft(find.text(pt.sendState_sendingPercent(42))).dy,
      lessThan(tester.getTopLeft(find.textContaining('3:12')).dy),
    );
  });

  testWidgets('English «Details missing» at 1.0 stays beside the text', (
    tester,
  ) async {
    await _pump(tester, _recording(), locale: 'en');

    expect(
      tester
          .getTopLeft(find.text(AppLocalizationsEn().sendState_missingDetails))
          .dy,
      lessThan(tester.getTopLeft(find.textContaining('1:05')).dy),
    );
  });

  testWidgets('Swahili «Taarifa hazijakamilika» at 1.0 goes under the '
      'figures, whole', (tester) async {
    await _pump(tester, _recording(), locale: 'sw');

    final figures = find.textContaining('1:05');
    expect(_oneLine(tester, figures), isTrue);
    expect(
      tester
          .getTopLeft(find.text(AppLocalizationsSw().sendState_missingDetails))
          .dy,
      greaterThanOrEqualTo(tester.getBottomLeft(figures).dy),
    );
  });
}
