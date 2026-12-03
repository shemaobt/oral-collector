import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/shared/widgets/app_field.dart';

import '../../../support/router_app.dart';

const _consent =
    'I confirm that the person agreed to be recorded, with a signed form or '
    'consent spoken and recorded.';

class _EmptyServer implements StorytellerRepository {
  @override
  Future<List<Storyteller>> listByProject(String projectId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not expected in test');
}

class _FullPhone extends LocalStorytellerRepository {
  _FullPhone(super.db);

  @override
  Future<void> insertLocal(
    Storyteller storyteller, {
    String syncStatus = 'local',
  }) async => throw Exception('disk full');
}

class _Offline extends ProjectStorytellersNotifier {
  _Offline(this._answer, this._updates);

  final Completer<void> _answer;
  final List<String> _updates;

  @override
  ProjectStorytellersState build() => ProjectStorytellersState(
    projectId: 'p1',
    storytellers: [
      Storyteller(
        id: 's1',
        projectId: 'p1',
        name: 'Ana Mbala',
        sex: StorytellerSex.female,
        externalAcceptanceConfirmed: true,
        createdAt: DateTime(2026),
      ),
    ],
  );

  @override
  Future<Storyteller?> update(
    String id, {
    String? name,
    StorytellerSex? sex,
    int? age,
    String? location,
    String? dialect,
  }) async {
    _updates.add(id);
    await _answer.future;
    state = state.copyWith(error: const NetworkException());
    return null;
  }
}

Future<LocalStorytellerRepository> _openForm(
  WidgetTester tester, {
  LocalStorytellerRepository Function(AppDatabase) store =
      LocalStorytellerRepository.new,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = store(db);
  await pumpApp(
    tester,
    at: '/project/p1/storytellers/new',
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(_EmptyServer()),
    ],
  );
  return phone;
}

Finder get _name => find.byType(AppField).at(0);
Finder get _age => find.byType(AppField).at(1);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

void main() {
  testWidgets('«Save» waits for the tick, then keeps the storyteller on the '
      'phone once and returns to the list', (tester) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: false),
    );
    await _tap(tester, 'Save');
    expect(await phone.getPendingSyncs(), isEmpty);

    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await settle(tester);

    final [saved] = await phone.getPendingSyncs();
    expect(saved.name, 'Beto Nzinga');
    expect(saved.sex, 'female');
    expect(saved.syncStatus, 'local');
    expect(saved.externalAcceptanceConfirmed, isTrue);
    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(find.text('Beto Nzinga'), findsOneWidget);
  });

  testWidgets('a save that fails keeps what was typed and says so', (
    tester,
  ) async {
    await _openForm(tester, store: _FullPhone.new);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    await _tap(tester, _consent);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
    expect(find.text('Beto Nzinga'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isEnabled: true),
    );
    await settle(tester);
  });

  testWidgets('an edit that fails offline still says there is no connection', (
    tester,
  ) async {
    final answer = Completer<void>();
    final updates = <String>[];
    await pumpApp(
      tester,
      at: '/project/p1/storytellers/s1/edit',
      overrides: [
        projectStorytellersNotifierProvider.overrideWith(
          () => _Offline(answer, updates),
        ),
      ],
    );

    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    expect(updates, ['s1']);
    answer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('connection'), findsOneWidget);
    expect(find.text('Could not save. Try again.'), findsNothing);
    await settle(tester);
  });

  testWidgets('the close disc returns to the list and creates nothing', (
    tester,
  ) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await tester.tap(find.bySemanticsLabel('Close'));
    await settle(tester);

    expect(find.byType(StorytellerFormScreen), findsNothing);
    expect(await phone.getPendingSyncs(), isEmpty);
  });

  testWidgets('an age of 150 is refused under its field and creates nothing', (
    tester,
  ) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    await tester.enterText(_age, '150');
    await _tap(tester, _consent);
    await _tap(tester, 'Save');

    expect(find.text('Write an age between 1 and 120.'), findsOneWidget);
    expect(await phone.getPendingSyncs(), isEmpty);

    await tester.enterText(_age, '72');
    await settle(tester);
    expect(find.text('Write an age between 1 and 120.'), findsNothing);
  });

  testWidgets('the explanation of consent opens and «Got it» loses nothing', (
    tester,
  ) async {
    await _openForm(tester);
    const explanation =
        "Before recording, ask for the person's consent: a signed form, or "
        'consent spoken aloud and recorded. Keep that record with whoever '
        'looks after the project.';

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'How to record consent');
    expect(find.text(explanation), findsOneWidget);

    await _tap(tester, 'Got it');
    expect(find.text(explanation), findsNothing);
    expect(find.text('Beto Nzinga'), findsOneWidget);
  });
}
