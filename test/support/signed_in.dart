import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';

Override signedInAs(String id) =>
    authNotifierProvider.overrideWith(() => SignedInAs(id));

class SignedInAs extends AuthNotifier {
  SignedInAs(this._id);

  final String _id;

  @override
  AuthState build() => AuthState(currentUser: _user(_id));

  void switchTo(String id) => state = AuthState(currentUser: _user(id));

  void signOut() => state = const AuthState();
}

User _user(String id) =>
    User(id: id, email: '$id@x.org', isPlatformAdmin: false);
