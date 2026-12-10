import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/auth/auth_notifier.dart';
import 'package:oral_collector/core/auth/auth_repository.dart';
import 'package:oral_collector/core/auth/providers.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/router/app_router.dart';
import 'package:oral_collector/core/theme/app_theme.dart';
import 'package:oral_collector/features/auth/domain/entities/user.dart';
import 'package:oral_collector/features/auth/presentation/login_screen.dart';
import 'package:oral_collector/features/auth/presentation/signup_screen.dart';
import 'package:oral_collector/features/auth/presentation/widgets/entrance_fields.dart';
import 'package:oral_collector/features/home/presentation/home_screen.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_notifier.dart';
import 'package:oral_collector/features/home/presentation/notifiers/home_state.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/app_button.dart';
import 'package:oral_collector/shared/widgets/app_password_field.dart';
import 'package:oral_collector/shared/widgets/status_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/router_app.dart';
import '../../../support/system_back.dart';

class _NoSession extends AuthNotifier {
  @override
  Future<void> restoreSession() async {}
}

class _QuietHome extends HomeNotifier {
  @override
  HomeState build() => const HomeState();

  @override
  Future<void> refreshAll() async {}
}

typedef _Session = ({User user, String accessToken, String refreshToken});

class _Held implements AuthRepository {
  final answers = <Completer<_Session>>[];

  Future<_Session> _hold() {
    final answer = Completer<_Session>();
    answers.add(answer);
    return answer.future;
  }

  @override
  Future<_Session> login(String email, String password) => _hold();

  @override
  Future<_Session> signup(String email, String password, String? name) =>
      _hold();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _fill(WidgetTester tester, List<String> texts) async {
  for (final (i, text) in texts.indexed) {
    await tester.enterText(find.byType(EditableText).at(i), text);
  }
}

Future<AppLocalizations> _pumpSignIn(
  WidgetTester tester, {
  required Size size,
  FakeViewPadding padding = const FakeViewPadding(top: 47, bottom: 34),
  Locale locale = const Locale('en'),
  Widget home = const LoginScreen(),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = padding;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith(_NoSession.new),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  return lookupAppLocalizations(locale);
}

final _password = find.descendant(
  of: find.byType(AppPasswordField),
  matching: find.byType(EditableText),
);

Future<void> _focusPassword(WidgetTester tester, double keyboard) async {
  await tester.ensureVisible(_password);
  await tester.pumpAndSettle();
  await tester.tap(_password);
  await tester.pump();
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  await tester.pumpAndSettle();
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(rootBundle.load('assets/fonts/$file'));
  }
  await loader.load();
}

double _sheetTop(WidgetTester tester) =>
    tester.getTopLeft(find.byType(BackdropFilter).first).dy;

double _photoBottomInFull(WidgetTester tester) => tester
    .getTopLeft(
      find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient != null,
      ),
    )
    .dy;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  setUpAll(() async {
    await _loadFont('Geist', ['Geist-Medium.ttf', 'Geist-SemiBold.ttf']);
    await _loadFont('CaveatBrush', ['CaveatBrush-Regular.ttf']);
  });

  testWidgets('on a tall phone the sheet starts as low as its content allows '
      'and the photo shows down to it', (tester) async {
    final l10n = await _pumpSignIn(tester, size: const Size(390, 844));
    final last = find.widgetWithText(AppButton, l10n.auth_createAccount);

    expect(tester.getBottomLeft(last).dy, 844 - 34 - 40);
    expect(_sheetTop(tester), greaterThan(47 + 178));
    expect(_photoBottomInFull(tester), _sheetTop(tester));
  });

  testWidgets('on a short phone the sheet starts where it did', (tester) async {
    await _pumpSignIn(tester, size: const Size(360, 640));

    expect(_sheetTop(tester), 47 + 178);
  });

  testWidgets('with the keyboard open the sheet starts where it did', (
    tester,
  ) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await _pumpSignIn(tester, size: const Size(390, 844));

    expect(_sheetTop(tester), 47 + 178);
  });

  testWidgets('as the keyboard starts to rise the sheet follows it, with no '
      'jump', (tester) async {
    await _pumpSignIn(tester, size: const Size(390, 844));
    final atRest = _sheetTop(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 10);
    await tester.pump();

    expect(_sheetTop(tester), atRest - 10);
  });

  testWidgets('on a very tall screen the sheet starts at 60% of it', (
    tester,
  ) async {
    await _pumpSignIn(tester, size: const Size(430, 1600));

    expect(_sheetTop(tester), 960);
  });

  for (final (typed, passwordErrors) in const [('x', 1), ('longenough', 0)]) {
    testWidgets(
      'with the keyboard open on the password, the field and the whole sign-in '
      'button stay above it, typed into or refused with $passwordErrors '
      'password errors, and the photo stays put',
      (tester) async {
        const keyboard = 336.0;
        const height = 844.0;
        const visibleBottom = height - keyboard;
        final l10n = await _pumpSignIn(tester, size: const Size(390, height));
        final photo = find.image(const AssetImage('assets/hero_login.jpg'));
        final photoTop = tester.getTopLeft(photo).dy;
        final signIn = find.widgetWithText(AppButton, l10n.auth_signIn);

        void expectClear() {
          expect(
            tester.getBottomLeft(_password).dy,
            lessThanOrEqualTo(visibleBottom),
          );
          expect(
            tester.getBottomLeft(signIn).dy,
            lessThanOrEqualTo(visibleBottom),
          );
          expect(tester.getTopLeft(photo).dy, photoTop);
        }

        await _focusPassword(tester, keyboard);
        expectClear();

        await tester.enterText(_password, typed);
        await tester.pumpAndSettle();
        expectClear();

        await tester.tap(signIn);
        await tester.pumpAndSettle();
        expect(find.text(l10n.auth_emailRequired), findsOne);
        expect(
          find.text(l10n.auth_passwordTooShort),
          findsExactly(passwordErrors),
        );
        expectClear();
      },
    );
  }

  for (final (screen, fields, button, error) in [
    (
      const LoginScreen() as Widget,
      ['a@b.co', 'longenough'],
      (AppLocalizations l10n) => l10n.auth_signIn,
      const ServerException(statusCode: 500) as Object,
    ),
    (
      const SignupScreen(),
      ['Ana', 'a@b.co', 'longenough'],
      (AppLocalizations l10n) => l10n.auth_createAccount,
      const NetworkException(),
    ),
  ]) {
    testWidgets('with the keyboard open on the password, a server refusal on '
        '${screen.runtimeType} shows its band and keeps the whole button above '
        'the keyboard', (tester) async {
      const keyboard = 336.0;
      const height = 844.0;
      final repo = _Held();
      final l10n = await _pumpSignIn(
        tester,
        size: const Size(390, height),
        home: screen,
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      await _fill(tester, fields);
      await _focusPassword(tester, keyboard);
      final action = find.widgetWithText(AppButton, button(l10n));

      await tester.tap(action);
      await tester.pump();
      repo.answers.last.completeError(error);
      await tester.pumpAndSettle();

      expect(find.byType(StatusBanner), findsOne);
      expect(
        tester.getRect(action).bottom,
        lessThanOrEqualTo(height - keyboard),
      );
    });
  }

  testWidgets(
    'with the password focused, the forgot-password link and the sign-in '
    'button stay their own screen-reader nodes',
    (tester) async {
      final l10n = await _pumpSignIn(tester, size: const Size(390, 844));
      await _focusPassword(tester, 336);

      for (final label in [l10n.auth_forgotPassword, l10n.auth_signIn]) {
        final enclosing = <SemanticsData>[];
        for (
          var node = tester.getSemantics(find.text(label)).parent;
          node != null;
          node = node.parent
        ) {
          enclosing.add(node.getSemanticsData());
        }
        expect(
          enclosing.where((node) => node.flagsCollection.isTextField),
          isEmpty,
        );
      }
    },
  );

  testWidgets(
    'on a short landscape phone with the keyboard open, the password stays '
    'below the status bar and scrolling brings the sign-in button into view',
    (tester) async {
      const keyboard = 162.0;
      const height = 320.0;
      const statusBar = 24.0;
      const visible = height - keyboard;
      final l10n = await _pumpSignIn(
        tester,
        size: const Size(568, height),
        padding: const FakeViewPadding(top: statusBar, bottom: 21),
      );
      await _focusPassword(tester, keyboard);
      final signIn = find.widgetWithText(AppButton, l10n.auth_signIn);

      expect(
        tester.getTopLeft(find.byType(EntrancePasswordField)).dy,
        greaterThanOrEqualTo(statusBar),
      );
      expect(tester.getBottomLeft(_password).dy, lessThanOrEqualTo(visible));
      expect(tester.getBottomLeft(signIn).dy, greaterThan(visible));

      await tester.drag(_password, const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(tester.getBottomLeft(signIn).dy, lessThanOrEqualTo(visible));
    },
  );

  for (final width in const [390.0, 320.0]) {
    for (final code in const ['pt', 'id', 'es', 'fr']) {
      testWidgets(
        'in $code at $width wide the title fits the sheet and is the one '
        'top heading',
        (tester) async {
          final l10n = await _pumpSignIn(
            tester,
            size: Size(width, 844),
            locale: Locale(code),
          );
          final title = find.text(l10n.auth_welcomeBack);

          expect(tester.takeException(), isNull);
          final paragraph = tester.renderObject<RenderParagraph>(title);
          final glyphs = paragraph.getBoxesForSelection(
            TextSelection(
              baseOffset: 0,
              extentOffset: l10n.auth_welcomeBack.length,
            ),
          );
          expect(
            glyphs.map((glyph) => glyph.right),
            everyElement(lessThanOrEqualTo(paragraph.size.width)),
          );
          expect(
            find.semantics.byPredicate(
              (node) => node.getSemanticsData().headingLevel == 1,
            ),
            findsOne,
          );
          expect(tester.getSemantics(title).getSemanticsData().headingLevel, 1);
        },
      );
    }
  }

  group('the failed band', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final band = find.text(
      '${l10n.auth_failCredentialsTitle} ${l10n.auth_failCredentialsBody}',
      findRichText: true,
    );
    final otherBand = find.textContaining(
      l10n.auth_failOtherTitle,
      findRichText: true,
    );
    final signIn = find.widgetWithText(AppButton, l10n.auth_signIn);
    late _Held repo;

    Future<void> pumpAt(WidgetTester tester, String at) {
      repo = _Held();
      return pumpApp(
        tester,
        at: at,
        auth: _NoSession.new,
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          homeNotifierProvider.overrideWith(_QuietHome.new),
        ],
      );
    }

    Future<void> answer(WidgetTester tester, {Object? error}) async {
      final last = repo.answers.last;
      error == null
          ? last.complete((
              user: const User(
                id: 'u',
                email: 'a@b.co',
                isPlatformAdmin: false,
              ),
              accessToken: 'at',
              refreshToken: 'rt',
            ))
          : last.completeError(error);
      await tester.pumpAndSettle();
    }

    Future<void> refuse(WidgetTester tester) async {
      await pumpAt(tester, '/login');
      await _fill(tester, ['a@b.co', 'longenough']);
      await tester.tap(signIn);
      await tester.pump();
      await answer(tester, error: const UnauthorizedException());
    }

    testWidgets('a refused sign-in says the e-mail or password is wrong, '
        'to the screen reader too, and typing keeps it', (tester) async {
      await refuse(tester);

      expect(band, findsOne);
      expect(
        tester
            .getSemantics(band)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );

      await tester.enterText(find.byType(EditableText).first, 'a@b.com');
      await tester.pumpAndSettle();
      expect(band, findsOne);
    });

    testWidgets('the next «Entrar» clears the band as its try starts', (
      tester,
    ) async {
      await refuse(tester);
      await tester.tap(signIn);
      await tester.pump();

      expect(band, findsNothing);
    });

    testWidgets('a new failure shows its own band', (tester) async {
      await refuse(tester);
      await tester.tap(signIn);
      await tester.pump();
      await answer(tester, error: const ServerException(statusCode: 500));

      expect(band, findsNothing);
      expect(otherBand, findsOne);
    });

    testWidgets('the right password after a refused one opens Início', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({});
      await refuse(tester);
      await tester.tap(signIn);
      await tester.pump();
      await answer(tester);

      expect(find.byType(HomeScreen), findsOne);
    });

    testWidgets('a sign-up that fails after the person went to sign-in '
        'shows no band there', (tester) async {
      await pumpAt(tester, '/signup');
      await _fill(tester, ['Ana', 'a@b.co', 'longenough']);
      await tester.tap(find.widgetWithText(AppButton, l10n.auth_createAccount));
      await tester.pump();
      await tester.ensureVisible(find.text(l10n.auth_haveAccountSignIn));
      await tester.tap(find.text(l10n.auth_haveAccountSignIn));
      await tester.pumpAndSettle();
      await answer(tester, error: const ConflictException());
      await tester.pump(const Duration(seconds: 10));

      expect(find.text(l10n.auth_welcomeBack), findsOne);
      expect(otherBand, findsNothing);
    });

    List<String> backClaims(WidgetTester tester) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final claims = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
            claims.add(call.method);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      return claims;
    }

    testWidgets('a refused sign-up keeps the pushed form and does not take '
        'the back from the keyboard, so one back only closes the keyboard', (
      tester,
    ) async {
      await pumpAt(tester, '/login');
      await tester.ensureVisible(find.text(l10n.auth_createAccount));
      await tester.tap(find.text(l10n.auth_createAccount));
      await tester.pumpAndSettle();
      await _fill(tester, ['Ana', 'a@b.co', 'longenough']);
      final form = tester.state(find.byType(SignupScreen));
      final claims = backClaims(tester);

      await tester.tap(find.widgetWithText(AppButton, l10n.auth_createAccount));
      await tester.pump();
      await answer(tester, error: const ServerException(statusCode: 500));

      expect(claims, isEmpty);
      expect(tester.state(find.byType(SignupScreen)), same(form));
      expect(find.text('a@b.co'), findsOne);

      await simulateSystemBack();
      await tester.pumpAndSettle();
      expect(find.text(l10n.auth_welcomeBack), findsOne);
    });

    testWidgets('a refused sign-in keeps what was typed and does not take '
        'the back from the keyboard', (tester) async {
      await pumpAt(tester, '/login');
      await _fill(tester, ['a@b.co', 'longenough']);
      final form = tester.state(find.byType(LoginScreen));
      final claims = backClaims(tester);

      await tester.tap(signIn);
      await tester.pump();
      await answer(tester, error: const UnauthorizedException());

      expect(claims, isEmpty);
      expect(tester.state(find.byType(LoginScreen)), same(form));
      expect(find.text('a@b.co'), findsOne);
    });
  });

  group('the pages sign-in opens', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    for (final opener in [l10n.auth_createAccount, l10n.auth_forgotPassword]) {
      testWidgets('on the phone, «$opener» then a system back shows sign-in', (
        tester,
      ) async {
        await pumpApp(tester, at: '/login', auth: _NoSession.new);
        await tester.ensureVisible(find.text(opener));
        await tester.tap(find.text(opener));
        await tester.pumpAndSettle();
        expect(find.text(l10n.auth_welcomeBack), findsNothing);

        await simulateSystemBack();
        await tester.pumpAndSettle();

        expect(find.text(l10n.auth_welcomeBack), findsOne);
      });
    }

    for (final (opener, path) in [
      (l10n.auth_createAccount, '/signup'),
      (l10n.auth_forgotPassword, '/forgot-password'),
    ]) {
      testWidgets('on the web «$opener» changes the address to $path', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          at: '/login',
          auth: _NoSession.new,
          overrides: [isWebPlatformProvider.overrideWithValue(true)],
        );
        await tester.ensureVisible(find.text(opener));
        await tester.tap(find.text(opener));
        await tester.pumpAndSettle();

        expect(
          app.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
          path,
        );
      });
    }
  });
}
