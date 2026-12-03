import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/storyteller_form_screen.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_row.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

import '../../../support/router_app.dart';

Storyteller _storyteller(String id, String name, {required String createdBy}) =>
    Storyteller(
      id: id,
      projectId: 'p1',
      name: name,
      sex: StorytellerSex.female,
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

var _rolesAnswered = Completer<void>();

class _ProjectManagerOnServer extends RoleNotifier {
  @override
  RoleState build() => const RoleState();

  @override
  Future<void> fetchRoleForProject(String projectId) async {
    await _rolesAnswered.future;
    state = const RoleState(projectRoles: {'p1': 'manager'}, fetched: true);
  }
}

final _ana = _storyteller('s1', 'Ana Mbala', createdBy: 'u1');
final _beto = _storyteller('s2', 'Beto Nzinga', createdBy: 'u2');

Finder _next(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(StorytellerRow)),
  matching: find.byType(BrushSign),
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<Storyteller> held, {
  bool manager = false,
}) => pumpApp(
  tester,
  at: '/project/p1/storytellers',
  overrides: [
    if (manager) roleNotifierProvider.overrideWith(_ProjectManagerOnServer.new),
    projectStorytellersNotifierProvider.overrideWith(() => _Held(held)),
  ],
);

void main() {
  testWidgets('a swipe to the left asks nothing and deletes nothing', (
    tester,
  ) async {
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

    expect(_next('Ana Mbala'), findsOneWidget);
    expect(_next('Beto Nzinga'), findsNothing);

    await tester.tap(find.text('Beto Nzinga'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsNothing);

    await tester.tap(find.text('Ana Mbala'));
    await settle(tester);
    expect(find.byType(StorytellerFormScreen), findsOneWidget);
  });

  testWidgets('a manager whose roles are not loaded yet opens every '
      'storyteller', (tester) async {
    _rolesAnswered = Completer<void>();
    await _pump(tester, [_ana, _beto], manager: true);
    expect(_next('Beto Nzinga'), findsNothing);

    _rolesAnswered.complete();
    await settle(tester);
    expect(_next('Ana Mbala'), findsOneWidget);
    expect(_next('Beto Nzinga'), findsOneWidget);
  });

  testWidgets('the list settles on its own project when another one is '
      'fetched', (tester) async {
    final app = await _pump(tester, [_ana]);

    await app.read(projectStorytellersNotifierProvider.notifier).fetch('p2');
    await settle(tester);

    expect(find.text('Ana Mbala'), findsOneWidget);
  });

  testWidgets('with no storyteller it says so', (tester) async {
    await _pump(tester, const []);

    expect(find.text('No storytellers yet'), findsOneWidget);
  });
}
