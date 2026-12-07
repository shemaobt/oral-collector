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

class _LateInNovember extends FakeAdminData {
  @override
  Future<List<Project>> fetchAllProjects() async => [
    Project(
      id: 'p1',
      name: 'Atos',
      languageId: 'l1',
      memberCount: 18,
      recordingCount: 226,
      totalDurationSeconds: 117 * 3600 + 45 * 60,
      createdAt: DateTime(2026, 11, 28, 12),
    ),
  ];
}

Future<void> _loadGeist() async {
  final loader = FontLoader('Geist');
  for (final weight in ['Medium', 'SemiBold']) {
    final bytes = File('assets/fonts/Geist-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadGeist);

  testWidgets('at 1024 px the projects table cuts neither a heading nor a '
      'two-digit created day', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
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

    final cut = [
      for (final words in [
        'Projeto',
        'Idioma',
        'Membros',
        'Gravações',
        'Duração',
        'Criado em',
        '117 h 45 min',
        '28 nov 2026',
      ])
        if (tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.descendant(
                  of: find.byType(AppTable),
                  matching: find.text(words),
                ),
                matching: find.byType(RichText),
              ),
            )
            .didExceedMaxLines)
          words,
    ];

    expect(cut, isEmpty);
  });
}
