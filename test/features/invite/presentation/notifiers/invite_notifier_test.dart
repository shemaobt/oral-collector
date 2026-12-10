import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_state.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/invite/data/providers.dart';
import 'package:oral_collector/features/invite/domain/entities/invite.dart';
import 'package:oral_collector/features/invite/domain/repositories/invite_repository.dart';
import 'package:oral_collector/features/invite/presentation/notifiers/invite_notifier.dart';
import 'package:oral_collector/l10n/app_localizations_en.dart';
import 'package:oral_collector/shared/utils/error_helpers.dart';

class _MockInviteRepository extends Mock implements InviteRepository {}

/// Auth notifier cujo refresh sempre falha transitoriamente, para asseverar que
/// o `handleUnauthorized()` fire-and-forget engole a falha (ENG-141) em vez de
/// vazar um erro assíncrono.
class _ThrowingAuthNotifier extends AuthNotifier {
  @override
  Future<bool> handleUnauthorized() async => throw const TimeoutException();
}

class _Session extends AuthNotifier {
  @override
  AuthState build() => const AuthState();

  void signIn(String id) => state = AuthState(
    currentUser: User(id: id, email: '$id@x.org', isPlatformAdmin: false),
  );

  void signOut() => state = const AuthState();
}

const _invite = Invite(
  id: 'i1',
  projectId: 'g',
  projectName: 'Guarani',
  role: 'member',
  status: 'pending',
);

/// Sink que registra os erros reportados, para asseverar que o detalhe técnico
/// é encaminhado (5xx) ou silenciado (401) sem depender de um mock.
class _RecordingReporter implements ErrorReporter {
  final List<Object> reported = [];

  @override
  void reportError(
    Object error,
    StackTrace? stackTrace, {
    Map<String, String>? tags,
    Map<String, Object?>? context,
    ErrorLevel level = ErrorLevel.error,
  }) {
    reported.add(error);
  }

  @override
  void addBreadcrumb(
    String message, {
    String? category,
    ErrorLevel level = ErrorLevel.info,
    Map<String, Object?>? data,
  }) {}

  @override
  void setUser({
    String? id,
    String? username,
    String? email,
    Map<String, Object?>? data,
  }) {}

  @override
  void clearUser() {}

  @override
  void setTag(String key, String value) {}
}

void main() {
  final l10n = AppLocalizationsEn();
  late _MockInviteRepository repo;
  late _RecordingReporter reporter;

  setUp(() {
    repo = _MockInviteRepository();
    reporter = _RecordingReporter();
  });

  ProviderContainer makeContainer({bool throwingAuth = false}) {
    final container = ProviderContainer(
      overrides: [
        inviteRepositoryProvider.overrideWithValue(repo),
        errorReporterProvider.overrideWithValue(reporter),
        authNotifierProvider.overrideWith(
          throwingAuth ? _ThrowingAuthNotifier.new : _Session.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('acceptInvite', () {
    test('um erro de servidor produz uma mensagem amigável (não o código '
        'cru) e o detalhe técnico vai para o reporter', () async {
      when(
        () => repo.acceptInvite(any()),
      ).thenThrow(const ServerException(statusCode: 500, code: 'server_500'));
      final container = makeContainer();
      final notifier = container.read(inviteNotifierProvider.notifier);

      final ok = await notifier.acceptInvite('i-1');

      expect(ok, isFalse);
      final error = container.read(inviteNotifierProvider).error;
      expect(error, isNotNull);
      final shown = friendlyErrorFor(error!, l10n);
      expect(shown, l10n.error_serverFailure);
      expect(shown, isNot(contains('server_500')));
      expect(reporter.reported.single, isA<ServerException>());
    });

    test(
      'um 401 não vaza erro na UI e dispara o refresh fire-and-forget',
      () async {
        when(
          () => repo.acceptInvite(any()),
        ).thenThrow(const UnauthorizedException());
        final container = makeContainer(throwingAuth: true);
        final notifier = container.read(inviteNotifierProvider.notifier);

        bool? ok;
        Object? uncaught;
        await runZonedGuarded(() async {
          ok = await notifier.acceptInvite('i-1');
          await Future<void>.delayed(Duration.zero);
        }, (error, _) => uncaught = error);

        expect(ok, isFalse);
        expect(container.read(inviteNotifierProvider).error, isNull);
        expect(
          uncaught,
          isNull,
          reason: 'a falha transitória do refresh não pode escapar',
        );
        expect(
          reporter.reported,
          isEmpty,
          reason: '401 é fluxo de refresh esperado, não erro a telemetrar',
        );
      },
    );
  });

  group('declineInvite', () {
    test('um 401 não vaza erro e retorna false', () async {
      when(
        () => repo.declineInvite(any()),
      ).thenThrow(const UnauthorizedException());
      final container = makeContainer(throwingAuth: true);
      final notifier = container.read(inviteNotifierProvider.notifier);

      bool? ok;
      Object? uncaught;
      await runZonedGuarded(() async {
        ok = await notifier.declineInvite('i-1');
        await Future<void>.delayed(Duration.zero);
      }, (error, _) => uncaught = error);

      expect(ok, isFalse);
      expect(container.read(inviteNotifierProvider).error, isNull);
      expect(uncaught, isNull);
    });
  });

  group('fetchInvites', () {
    test('um 401 não vaza erro e encerra o loading', () async {
      when(
        () => repo.fetchMyInvites(),
      ).thenThrow(const UnauthorizedException());
      final container = makeContainer(throwingAuth: true);
      final notifier = container.read(inviteNotifierProvider.notifier);

      Object? uncaught;
      await runZonedGuarded(() async {
        await notifier.fetchInvites();
        await Future<void>.delayed(Duration.zero);
      }, (error, _) => uncaught = error);

      final state = container.read(inviteNotifierProvider);
      expect(state.error, isNull);
      expect(state.isLoading, isFalse);
      expect(uncaught, isNull);
      expect(reporter.reported, isEmpty);
    });
  });

  group('a fetch answer never outlives what came after it', () {
    late List<Completer<List<Invite>>> answers;
    late ProviderContainer container;

    setUp(() {
      answers = [];
      when(() => repo.fetchMyInvites()).thenAnswer((_) {
        final answer = Completer<List<Invite>>();
        answers.add(answer);
        return answer.future;
      });
      when(() => repo.acceptInvite(any())).thenAnswer((_) async {});
      when(() => repo.declineInvite(any())).thenAnswer((_) async {});
      container = makeContainer();
    });

    InviteNotifier notifier() =>
        container.read(inviteNotifierProvider.notifier);
    List<String> shown() => [
      for (final i in container.read(inviteNotifierProvider).invites) i.id,
    ];
    _Session session() =>
        container.read(authNotifierProvider.notifier) as _Session;

    for (final (name, answer) in [
      ('accepted', (InviteNotifier n) => n.acceptInvite('i1')),
      ('declined', (InviteNotifier n) => n.declineInvite('i1')),
    ]) {
      test(
        'an invite $name while an older fetch was in flight stays gone',
        () async {
          final first = notifier().fetchInvites();
          answers.single.complete([_invite]);
          await first;
          final older = notifier().fetchInvites();

          expect(await answer(notifier()), isTrue);
          answers.last.complete([_invite]);
          await older;

          expect(shown(), isEmpty);
          expect(container.read(inviteNotifierProvider).isLoading, isFalse);
        },
      );
    }

    test(
      'an older fetch landing after a newer one does not overwrite it',
      () async {
        final older = notifier().fetchInvites();
        final newer = notifier().fetchInvites();
        answers.last.complete([]);
        await newer;
        answers.first.complete([_invite]);
        await older;

        expect(shown(), isEmpty);
        expect(container.read(inviteNotifierProvider).isLoading, isFalse);
      },
    );

    test(
      'the next person starts with none of the last one\'s invites',
      () async {
        session().signIn('a');
        final fetch = notifier().fetchInvites();
        answers.single.complete([_invite]);
        await fetch;
        expect(shown(), ['i1']);

        session()
          ..signOut()
          ..signIn('b');

        expect(shown(), isEmpty);
      },
    );

    test(
      'an answer for the last person landing after the switch never shows',
      () async {
        session().signIn('a');
        final fetch = notifier().fetchInvites();
        session()
          ..signOut()
          ..signIn('b');
        answers.single.complete([_invite]);
        await fetch;

        expect(shown(), isEmpty);
      },
    );
  });
}
