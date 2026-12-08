import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/features/auth/data/providers/role_provider.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_notifier.dart';
import 'package:oral_collector/features/storyteller/presentation/notifiers/project_storytellers_state.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storyteller_row.dart';
import 'package:oral_collector/features/storyteller/presentation/widgets/storytellers_section.dart';
import 'package:oral_collector/features/sync/presentation/notifiers/sync_notifier.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';
import 'package:oral_collector/shared/widgets/still_rows.dart';

import '../../../../support/router_app.dart';
import '../../../../support/text_scale.dart';

final _l10n = AppLocalizationsEn();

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

final _ana = _storyteller('s1', 'Ana Mbala', createdBy: 'u1');
final _beto = _storyteller('s2', 'Beto Nzinga', createdBy: 'u2');
final _stranger = _storyteller('s9', 'Zeca Other', createdBy: 'u1');

var _held = <Storyteller>[];
Completer<void>? _server;

class _Storytellers extends ProjectStorytellersNotifier {
  @override
  ProjectStorytellersState build() =>
      ProjectStorytellersState(projectId: 'p2', storytellers: [_stranger]);

  @override
  Future<void> fetch(String projectId) async {
    await _server?.future;
    state = ProjectStorytellersState(projectId: projectId, storytellers: _held);
  }
}

Future<void> _pump(WidgetTester tester, {bool manager = false}) async {
  await pumpAtTextScale(
    tester,
    overrides: [
      authNotifierProvider.overrideWith(FakeAuthNotifier.new),
      roleNotifierProvider.overrideWith(FakeRoleNotifier.new),
      canManageProjectProvider('p1').overrideWithValue(manager),
      syncNotifierProvider.overrideWith(OnlineSync.new),
      projectStorytellersNotifierProvider.overrideWith(_Storytellers.new),
    ],
    child: const Scaffold(
      body: SingleChildScrollView(child: StorytellersSection(projectId: 'p1')),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Finder _next(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(StorytellerRow)),
  matching: find.byType(BrushSign),
);

void main() {
  setUp(() {
    _held = [_ana, _beto];
    _server = null;
  });

  testWidgets('a member sees no «New storyteller» and edits only their own', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text(_l10n.storyteller_createTitle), findsNothing);
    expect(_next('Ana Mbala'), findsOneWidget);
    expect(_next('Beto Nzinga'), findsNothing);
  });

  testWidgets('a manager has «New storyteller» and edits every one', (
    tester,
  ) async {
    await _pump(tester, manager: true);

    expect(find.text(_l10n.storyteller_createTitle), findsOneWidget);
    expect(_next('Beto Nzinga'), findsOneWidget);
  });

  testWidgets('another project storytellers never show', (tester) async {
    _server = Completer<void>();
    await _pump(tester);

    expect(find.text('Zeca Other'), findsNothing);
    expect(find.byType(StillRows), findsOneWidget);
  });

  testWidgets('with no storyteller it says so', (tester) async {
    _held = const [];
    await _pump(tester);

    expect(find.text(_l10n.storyteller_empty), findsOneWidget);
  });
}
