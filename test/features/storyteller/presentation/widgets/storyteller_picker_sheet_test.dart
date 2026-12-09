import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/recent_storytellers.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_picker_sheet.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_state.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_sheet.dart';
import 'package:oral_collector/shared/widgets/person_row.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';

import '../../../../support/upload_progress.dart';

class _Storytellers extends ProjectStorytellersNotifier {
  _Storytellers(this._initial);

  final ProjectStorytellersState _initial;

  @override
  ProjectStorytellersState build() => _initial;

  @override
  Future<void> fetch(String projectId) async {}
}

class _Sync extends SyncNotifier {
  _Sync(this._initial);

  final SyncState _initial;

  @override
  SyncState build() => _initial;
}

Storyteller _person(String id, String name, String? place) => Storyteller(
  id: id,
  projectId: 'p',
  name: name,
  sex: StorytellerSex.male,
  location: place,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime(2024, 1, 1),
);

final _joaquim = _person('1', 'Seu Joaquim', 'Nonoai');
final _antonio = _person('2', 'Seu Antônio', 'Nonoai');
final _jorge = _person('3', 'Seu Jorge', 'Nonoai');
final _iraci = _person('4', 'Dona Iraci', 'Rio da Várzea');
final _teresa = _person('5', 'Dona Teresa', null);

Future<Object? Function()> _open(
  WidgetTester t, {
  List<Storyteller> held = const [],
  List<Storyteller> recent = const [],
  bool online = true,
  String? chosenId,
  bool showAddNew = false,
  SyncNotifier? sync,
}) async {
  Object? picked;
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(
          () => _Storytellers(
            ProjectStorytellersState(projectId: 'p', storytellers: held),
          ),
        ),
        syncNotifierProvider.overrideWith(
          () => sync ?? _Sync(SyncState(isOnline: online)),
        ),
        recentStorytellersProvider.overrideWith((_) async => recent),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('pt'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showAppSheet<Object?>(
              context: context,
              isScrollControlled: true,
              scrollable: false,
              builder: (_) => StorytellerPickerSheet(
                projectId: 'p',
                chosenId: chosenId,
                showAddNew: showAddNew,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return () => picked;
}

void main() {
  final everyone = [_joaquim, _antonio, _jorge, _iraci, _teresa];

  testWidgets('progress leaves the picker alone, the internet still moves it', (
    t,
  ) async {
    final sync = UploadingSync();
    await _open(t, sync: sync);

    expect(await buildsOf<StorytellerPickerSheet>(t, sync.advance), 0);

    sync.connect(false);
    await t.pump();
    expect(find.byType(StatusBanner), findsOneWidget);

    sync.connect(true);
    await t.pump();
    expect(find.byType(StatusBanner), findsNothing);
  });

  testWidgets('recent ones come first, then the rest without repeats', (
    t,
  ) async {
    await _open(t, held: everyone, recent: [_iraci]);

    expect(find.text('Recentes'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Dona Iraci'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Dona Iraci')).dy,
      lessThan(t.getTopLeft(find.text('Seu Joaquim')).dy),
    );
  });

  testWidgets('recent ones keep the order they were given in', (t) async {
    await _open(t, held: everyone, recent: [_iraci, _antonio]);

    expect(
      t.getTopLeft(find.text('Dona Iraci')).dy,
      lessThan(t.getTopLeft(find.text('Seu Antônio')).dy),
    );
  });

  testWidgets('searching by place folds the sections into one list', (t) async {
    await _open(t, held: everyone, recent: [_iraci]);

    await t.enterText(find.byType(TextField), 'Nonoai');
    await t.pumpAndSettle();

    expect(find.text('Seu Joaquim'), findsOneWidget);
    expect(find.text('Seu Antônio'), findsOneWidget);
    expect(find.text('Seu Jorge'), findsOneWidget);
    expect(find.text('Dona Iraci'), findsNothing);
    expect(find.text('Recentes'), findsNothing);
    expect(find.text('Todos'), findsNothing);
  });

  testWidgets('a person with no place has no second line', (t) async {
    await _open(t, held: [_teresa]);

    expect(find.text('Dona Teresa'), findsOneWidget);
    expect(find.text('Rio da Várzea'), findsNothing);
    expect(
      find.descendant(of: find.byType(PersonRow), matching: find.byType(Text)),
      findsNWidgets(2),
    );
  });

  testWidgets('offline with nobody held shows the calm notice', (t) async {
    await _open(t, online: false);

    expect(
      find.text('Sem internet. Os narradores aparecem quando você conectar.'),
      findsOneWidget,
    );
  });

  testWidgets('«Novo narrador» shows only where the sheet assigns', (t) async {
    await _open(t, held: everyone);
    expect(find.text('Novo narrador'), findsNothing);
  });

  testWidgets('the foot scrolls clear of the keyboard', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 700);
    addTearDown(t.view.reset);
    await _open(t, held: everyone, showAddNew: true);

    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pumpAndSettle();
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -2000));
    await t.pumpAndSettle();

    expect(
      t.getBottomLeft(find.text('Novo narrador')).dy,
      lessThanOrEqualTo(400),
    );
  });

  testWidgets('«Novo narrador» is offered at the foot when asked', (t) async {
    await _open(t, held: everyone, showAddNew: true);
    expect(find.text('Novo narrador'), findsOneWidget);
  });

  testWidgets('a row closes the sheet with that person', (t) async {
    final picked = await _open(t, held: everyone);

    await t.tap(find.text('Seu Jorge'));
    await t.pumpAndSettle();

    expect((picked() as Storyteller).id, '3');
  });

  testWidgets('in a window «Novo narrador» asks the caller to open the form', (
    t,
  ) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final picked = await _open(t, held: everyone, showAddNew: true);

    await t.tap(find.text('Novo narrador'));
    await t.pumpAndSettle();

    expect(picked(), isA<NewStorytellerRequest>());
  });
}
