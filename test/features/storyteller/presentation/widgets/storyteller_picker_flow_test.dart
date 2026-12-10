import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:oral_collector/core/router/navigation.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_picker.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'p',
    storytellers: [_person('1', 'Seu Joaquim')],
  );

  @override
  Future<void> fetch(String projectId) async {}
}

class _Sync extends SyncNotifier {
  @override
  SyncState build() => const SyncState(isOnline: true);
}

Storyteller _person(String id, String name) => Storyteller(
  id: id,
  projectId: 'p',
  name: name,
  sex: StorytellerSex.male,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2024, 1, 1),
);

class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextButton(
        onPressed: () => popOrGo(context, '/', _person('9', 'Dona Nova')),
        child: const Text('save'),
      ),
      TextButton(
        onPressed: () => popOrGo(context, '/'),
        child: const Text('cancel'),
      ),
    ],
  );
}

Future<Storyteller? Function()> _open(
  WidgetTester t, {
  bool wide = false,
}) async {
  if (wide) {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }
  Storyteller? picked;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => TextButton(
          onPressed: () async => picked = await showStorytellerPickerSheet(
            context,
            projectId: 'p',
            showAddNew: true,
          ),
          child: const Text('open'),
        ),
      ),
      for (final path in [
        '/project/:projectId/storytellers/new',
        '/new-storyteller/:projectId',
      ])
        GoRoute(
          path: path,
          builder: (_, _) => const Scaffold(body: _Form()),
        ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
        syncNotifierProvider.overrideWith(_Sync.new),
        recentStorytellersProvider.overrideWith((_) async => const []),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  await t.tap(find.text('Novo narrador'));
  await t.pumpAndSettle();
  return () => picked;
}

void main() {
  for (final wide in [false, true]) {
    final where = wide ? 'in a window' : 'on a phone';

    testWidgets('$where: saving the form closes the sheet with the new one', (
      t,
    ) async {
      final picked = await _open(t, wide: wide);

      await t.tap(find.text('save'));
      await t.pumpAndSettle();

      expect(picked()?.name, 'Dona Nova');
      expect(find.text('Novo narrador'), findsNothing);
    });

    testWidgets('$where: cancelling the form brings the sheet back', (t) async {
      final picked = await _open(t, wide: wide);

      await t.tap(find.text('cancel'));
      await t.pumpAndSettle();

      expect(find.text('Novo narrador'), findsOneWidget);
      expect(picked(), isNull);
    });
  }
}
