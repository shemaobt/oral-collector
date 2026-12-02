import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../support/router_app.dart';

Storyteller _storyteller(
  String id,
  String name, {
  required String createdBy,
  int? age,
  String? location,
}) => Storyteller(
  id: id,
  projectId: 'p1',
  name: name,
  sex: StorytellerSex.female,
  age: age,
  location: location,
  externalAcceptanceConfirmed: true,
  createdByUserId: createdBy,
  createdAt: DateTime(2026, 1, 1),
);

final _deleted = <String>[];

class _Held extends ProjectStorytellersNotifier {
  _Held(this._held);

  final List<Storyteller> _held;
  @override
  Future<void> fetch(String projectId) async => state =
      ProjectStorytellersState(projectId: projectId, storytellers: _held);

  @override
  Future<bool> delete(String id) async {
    _deleted.add(id);
    return true;
  }
}

class _Manager extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
    currentUser: User(id: 'boss', email: 'b@x.org', isPlatformAdmin: true),
  );
}

final _ana = _storyteller(
  's1',
  'Ana Mbala',
  createdBy: 'u1',
  age: 72,
  location: 'Rio das Cobras',
);
final _beto = _storyteller('s2', 'Beto Nzinga', createdBy: 'u2');

Finder _next(String id) => find.descendant(
  of: find.byKey(ValueKey('storyteller-$id')),
  matching: find.byWidgetPredicate(
    (w) => w is BrushSign && w.sign == Sign.next,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  List<Storyteller> held, {
  bool manager = false,
}) async {
  await pumpApp(
    tester,
    at: '/project/p1/storytellers',
    auth: manager ? _Manager.new : FakeAuthNotifier.new,
    overrides: [
      projectStorytellersNotifierProvider.overrideWith(() => _Held(held)),
    ],
  );
}

void main() {
  setUp(_deleted.clear);

  testWidgets('a swipe to the left on a row the person may change deletes '
      'nothing and asks nothing', (tester) async {
    await _pump(tester, [_ana, _beto]);

    await tester.drag(find.text('Ana Mbala'), const Offset(-400, 0));
    await settle(tester);

    expect(find.text('Delete storyteller?'), findsNothing);
    expect(_deleted, isEmpty);
    expect(find.text('Ana Mbala'), findsOneWidget);
  });

  testWidgets('a member opens the storyteller they created and no other', (
    tester,
  ) async {
    await _pump(tester, [_ana, _beto]);

    expect(_next('s1'), findsOneWidget);
    expect(_next('s2'), findsNothing);

    await tester.tap(find.text('Beto Nzinga'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsNothing);

    await tester.tap(find.text('Ana Mbala'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
  });

  testWidgets('a manager opens every storyteller', (tester) async {
    await _pump(tester, [_ana, _beto], manager: true);

    expect(_next('s1'), findsOneWidget);
    expect(_next('s2'), findsOneWidget);

    await tester.tap(find.text('Beto Nzinga'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
  });

  testWidgets('with no storyteller it says so and keeps «New storyteller»', (
    tester,
  ) async {
    await _pump(tester, const []);

    expect(find.text('No storytellers yet'), findsOneWidget);

    await tester.tap(find.text('New storyteller'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
  });
}
