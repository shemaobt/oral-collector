import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/recording/presentation/recording_detail_screen.dart';

import '../../support/router_app.dart';

class _Session extends FakeAuthNotifier {
  void expire() => state = const AuthState();

  void refreshUser() => state = state.copyWith(
    currentUser: const User(id: 'u1', email: 'x@b.c', isPlatformAdmin: false),
    isLoading: true,
  );
}

void main() {
  testWidgets('losing the session on a pushed screen goes to sign-in', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      at: '/recording/$recordingId',
      auth: _Session.new,
    );

    (app.read(authNotifierProvider.notifier) as _Session).expire();
    await settle(tester);

    expect(find.byType(LoginScreen), findsOne);
  });

  testWidgets('refreshing the signed-in user leaves the page alone', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      at: '/recording/$recordingId',
      auth: _Session.new,
    );

    (app.read(authNotifierProvider.notifier) as _Session).refreshUser();
    await settle(tester);

    expect(find.byType(RecordingDetailScreen), findsOne);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
