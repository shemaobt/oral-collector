import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/database/app_database.dart';
import 'package:oral_collector/features/storyteller/data/providers.dart';
import 'package:oral_collector/features/storyteller/data/repositories/local_storyteller_repository.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/domain/repositories/storyteller_repository.dart';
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

Future<LocalStorytellerRepository> _openForm(WidgetTester tester) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final phone = LocalStorytellerRepository(db);
  await pumpApp(
    tester,
    at: '/project/p1/storytellers/new',
    overrides: [
      localStorytellerRepositoryProvider.overrideWithValue(phone),
      storytellerApiRepositoryProvider.overrideWithValue(_EmptyServer()),
    ],
  );
  tester.view.physicalSize = const Size(1170, 4500);
  await tester.pump();
  return phone;
}

Finder get _name => find.byType(AppField).at(0);
Finder get _age => find.byType(AppField).at(1);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

void main() {
  testWidgets('an age of 150 is refused under its field and creates nothing', (
    tester,
  ) async {
    final phone = await _openForm(tester);

    await tester.enterText(_name, 'Beto Nzinga');
    await _tap(tester, 'Female');
    await tester.enterText(_age, '150');
    await _tap(tester, _consent);
    await _tap(tester, 'Create');

    expect(find.text('Write an age between 1 and 120.'), findsOneWidget);
    expect(await phone.getPendingSyncs(), isEmpty);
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
