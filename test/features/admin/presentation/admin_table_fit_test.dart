import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/admin/data/providers.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/shared/widgets/app_table.dart';

import '../../../support/admin_data.dart';
import '../../../support/router_app.dart';

const _name = 'Atos dos apóstolos nas aldeias do alto do rio';
const _language = 'Tikuna das comunidades do alto Solimões';

class _LateInNovember extends FakeAdminData {
  @override
  Future<List<Project>> fetchAllProjects() async => [
    Project(
      id: 'p1',
      name: _name,
      languageId: 'l1',
      languageName: _language,
      memberCount: 18,
      recordingCount: 226,
      totalDurationSeconds: 117 * 3600 + 45 * 60,
      createdAt: DateTime(2026, 11, 28, 12),
    ),
  ];
}

Future<void> _loadFont(String family) async {
  final loader = FontLoader(family);
  for (final weight in ['Medium', 'SemiBold']) {
    final bytes = File('assets/fonts/$family-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Geist');
    await _loadFont('NotoSans');
  });

  for (final language in [
    'ar',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'ko',
    'pt',
    'sw',
    'zh',
  ]) {
    testWidgets('at 1024 px in $language only the project\'s and the '
        'language\'s names are cut', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(
        tester,
        at: '/admin',
        auth: PlatformAdmin.new,
        settled: false,
        overrides: [
          isWebPlatformProvider.overrideWithValue(true),
          adminRepositoryProvider.overrideWithValue(_LateInNovember()),
        ],
      );
      tester.view.physicalSize = const Size(1024, 800) * 3;
      await settle(tester);

      final texts = tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(AppTable),
          matching: find.byType(RichText),
        ),
      );

      expect(texts, hasLength(12));
      expect([
        for (final text in texts)
          if (text.didExceedMaxLines) text.text.toPlainText(),
      ], unorderedEquals([_name, _language]));
    });
  }
}
