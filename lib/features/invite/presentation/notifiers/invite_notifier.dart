import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../data/providers.dart';
import '../../domain/repositories/invite_repository.dart';
import 'invite_state.dart';

final inviteNotifierProvider = NotifierProvider<InviteNotifier, InviteState>(
  InviteNotifier.new,
);

class InviteNotifier extends Notifier<InviteState> {
  final Set<String> _answered = {};
  int _fetches = 0;

  InviteRepository get _repo => ref.read(inviteRepositoryProvider);

  @override
  InviteState build() {
    ref.listen(
      authNotifierProvider.select((s) => s.currentUser?.id),
      (_, _) => _forgetPerson(),
    );
    return const InviteState();
  }

  void _forgetPerson() {
    _answered.clear();
    _fetches++;
    state = const InviteState();
  }

  Future<void> fetchInvites() async {
    final fetch = ++_fetches;
    bool isLatest() => fetch == _fetches;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final invites = await _repo.fetchMyInvites();
      if (!isLatest()) return;
      state = state.copyWith(
        invites: [
          for (final i in invites)
            if (!_answered.contains(i.id)) i,
        ],
        isLoading: false,
      );
    } on UnauthorizedException {
      if (isLatest()) state = state.copyWith(isLoading: false);
      // Fire-and-forget: handleUnauthorized pode propagar uma falha transitória
      // de refresh (ENG-141); aqui ela é ignorada (sessão preservada). Só
      // Exceptions, não Errors, para não mascarar bugs.
      unawaited(
        ref
            .read(authNotifierProvider.notifier)
            .handleUnauthorized()
            .catchError((_) => false, test: (e) => e is Exception),
      );
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      if (isLatest()) state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<bool> acceptInvite(String inviteId) async {
    state = state.copyWith(clearError: true);
    try {
      await _repo.acceptInvite(inviteId);
      _answered.add(inviteId);
      state = state.copyWith(
        invites: state.invites.where((i) => i.id != inviteId).toList(),
      );
      return true;
    } on UnauthorizedException {
      unawaited(
        ref
            .read(authNotifierProvider.notifier)
            .handleUnauthorized()
            .catchError((_) => false, test: (e) => e is Exception),
      );
      return false;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(error: e);
      return false;
    }
  }

  Future<bool> declineInvite(String inviteId) async {
    state = state.copyWith(clearError: true);
    try {
      await _repo.declineInvite(inviteId);
      _answered.add(inviteId);
      state = state.copyWith(
        invites: state.invites.where((i) => i.id != inviteId).toList(),
      );
      return true;
    } on UnauthorizedException {
      unawaited(
        ref
            .read(authNotifierProvider.notifier)
            .handleUnauthorized()
            .catchError((_) => false, test: (e) => e is Exception),
      );
      return false;
    } on Exception catch (e, st) {
      ref.read(errorReporterProvider).reportError(e, st);
      state = state.copyWith(error: e);
      return false;
    }
  }
}
