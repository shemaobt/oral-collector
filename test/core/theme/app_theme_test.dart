import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/app_colors.dart';
import 'package:oral_collector/core/theme/app_opacity.dart';
import 'package:oral_collector/core/theme/app_radii.dart';
import 'package:oral_collector/core/theme/app_spacing.dart';
import 'package:oral_collector/core/theme/app_theme.dart';

BorderRadiusGeometry? _radiusOf(ShapeBorder? shape) =>
    (shape as RoundedRectangleBorder?)?.borderRadius;

EdgeInsetsGeometry? _buttonPadding(ButtonStyle? style) =>
    style?.padding?.resolve(<WidgetState>{});

void _expectComponentRadiiFromTokens(ThemeData theme) {
  expect(
    _radiusOf(theme.cardTheme.shape),
    BorderRadius.circular(RadiusScale.r16),
  );
  expect(
    _radiusOf(theme.floatingActionButtonTheme.shape),
    BorderRadius.circular(RadiusScale.r16),
  );
}

void _expectPaddingFromTokens(ThemeData theme) {
  const buttonPadding = EdgeInsets.symmetric(horizontal: SpacingScale.s20);
  expect(_buttonPadding(theme.elevatedButtonTheme.style), buttonPadding);
  expect(_buttonPadding(theme.filledButtonTheme.style), buttonPadding);
}

const _brush = 'CaveatBrush';
const _sans = 'Geist';
const _noto = 'NotoSans';
const _lettersGeistLacks = 'ɛɔɓɗƙƴǝɨʉɲɣɖʋɩ';
const _dotted = 'ṣ';
const _geistText = 'Oral Collector: né, ñ, ç, 123';
final _sansSizes = {13.0, 15.0, 17.0, 24.0};
final _sansWeights = {FontWeight.w500, FontWeight.w600};

final _roles = <String, (String, double, FontWeight)>{
  'displayLarge': (_brush, 44, FontWeight.w400),
  'displayMedium': (_brush, 42, FontWeight.w400),
  'displaySmall': (_brush, 28, FontWeight.w400),
  'headlineLarge': (_brush, 28, FontWeight.w400),
  'headlineMedium': (_brush, 23, FontWeight.w400),
  'headlineSmall': (_sans, 24, FontWeight.w600),
  'titleLarge': (_sans, 17, FontWeight.w600),
  'titleMedium': (_sans, 15, FontWeight.w600),
  'titleSmall': (_sans, 13, FontWeight.w600),
  'bodyLarge': (_sans, 17, FontWeight.w500),
  'bodyMedium': (_sans, 15, FontWeight.w500),
  'bodySmall': (_sans, 13, FontWeight.w500),
  'labelLarge': (_sans, 15, FontWeight.w600),
  'labelMedium': (_sans, 13, FontWeight.w600),
  'labelSmall': (_sans, 13, FontWeight.w600),
};

Map<String, TextStyle?> _styles(TextTheme t) => {
  'displayLarge': t.displayLarge,
  'displayMedium': t.displayMedium,
  'displaySmall': t.displaySmall,
  'headlineLarge': t.headlineLarge,
  'headlineMedium': t.headlineMedium,
  'headlineSmall': t.headlineSmall,
  'titleLarge': t.titleLarge,
  'titleMedium': t.titleMedium,
  'titleSmall': t.titleSmall,
  'bodyLarge': t.bodyLarge,
  'bodyMedium': t.bodyMedium,
  'bodySmall': t.bodySmall,
  'labelLarge': t.labelLarge,
  'labelMedium': t.labelMedium,
  'labelSmall': t.labelSmall,
};

void _expectTypography(ThemeData theme) {
  final styles = _styles(theme.textTheme);
  for (final MapEntry(key: role, value: (family, size, weight))
      in _roles.entries) {
    final style = styles[role]!;
    expect(style.fontFamily, family, reason: role);
    expect(style.fontSize, size, reason: role);
    expect(style.fontWeight, weight, reason: role);
    expect(style.fontStyle, isNot(FontStyle.italic), reason: role);
    if (family == _brush) {
      expect(style.fontFamilyFallback, [_sans, _noto], reason: role);
    } else {
      expect(style.fontFamilyFallback, [_noto], reason: role);
      expect(_sansSizes, contains(style.fontSize), reason: role);
      expect(_sansWeights, contains(style.fontWeight), reason: role);
    }
  }
}

void _expectBrushTitles(ThemeData theme) {
  final style = theme.appBarTheme.titleTextStyle;
  expect(style?.fontFamily, _brush);
  expect(style?.fontSize, 28);
  expect(style?.fontFamilyFallback, [_sans, _noto]);
  expect(theme.appBarTheme.toolbarHeight, 64);
  final line = (theme.appBarTheme.shape! as Border).bottom;
  expect(line.width, 1.5);
  expect(line.color, theme.extension<AppColorSet>()!.border);
}

T? _on<T>(WidgetStateProperty<T>? p, [Set<WidgetState> s = const {}]) =>
    p?.resolve(s);

void _expectButtons(ThemeData theme) {
  final c = theme.extension<AppColorSet>()!;
  const stadium = StadiumBorder();
  final filled = theme.filledButtonTheme.style!;
  final elevated = theme.elevatedButtonTheme.style!;
  final outlined = theme.outlinedButtonTheme.style!;
  final icon = theme.iconButtonTheme.style!;

  for (final style in [filled, elevated]) {
    expect(_on(style.shape), stadium);
    expect(_on(style.minimumSize), const Size(0, 46));
    expect(_on(style.backgroundColor), c.accent);
    expect(_on(style.backgroundColor, {WidgetState.disabled}), c.surfaceAlt);
  }

  expect(_on(outlined.shape), stadium);
  expect(_on(outlined.minimumSize), const Size(0, 46));
  expect(_on(outlined.foregroundColor), c.primary);
  expect(_on(outlined.side), BorderSide(color: c.border, width: 1.5));

  expect(_on(icon.shape), const CircleBorder());
  expect(_on(icon.fixedSize), const Size(44, 44));
  expect(_on(icon.side), BorderSide(color: c.border, width: 1.5));
}

void _expectOverlays(ThemeData theme) {
  final c = theme.extension<AppColorSet>()!;
  final dialog = theme.dialogTheme;
  expect(dialog.backgroundColor, c.card);
  expect(_radiusOf(dialog.shape), BorderRadius.circular(RadiusScale.r24));

  expect(theme.popupMenuTheme.color, c.card);
  expect(_on(theme.menuTheme.style!.backgroundColor), c.card);

  expect(theme.dividerTheme.color, c.border);
}

void _expectControls(ThemeData theme) {
  final c = theme.extension<AppColorSet>()!;
  final progress = theme.progressIndicatorTheme;
  expect(progress.color, c.accent);
  expect(progress.linearTrackColor, c.surfaceAlt);
  expect(progress.circularTrackColor, c.surfaceAlt);

  expect(theme.sliderTheme.activeTrackColor, c.accent);
  expect(theme.sliderTheme.inactiveTrackColor, c.border);
}

void main() {
  for (final (name, theme) in [
    ('lightTheme', AppTheme.lightTheme),
    ('darkTheme', AppTheme.darkTheme),
  ]) {
    group('$name buttons', () {
      test('read as the design pills and round icon buttons', () {
        _expectButtons(theme);
      });

      testWidgets('filled button label reads in the labelLarge role', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: FilledButton(onPressed: () {}, child: const Text('Go')),
          ),
        );
        final style = DefaultTextStyle.of(
          tester.element(find.text('Go')),
        ).style;
        expect(style.fontFamily, theme.textTheme.labelLarge!.fontFamily);
        expect(style.fontSize, theme.textTheme.labelLarge!.fontSize);
        expect(style.fontWeight, theme.textTheme.labelLarge!.fontWeight);
      });

      testWidgets('danger style reads the error colour', (tester) async {
        late ButtonStyle danger;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) {
                danger = AppButtonStyles.danger(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        final c = theme.extension<AppColorSet>()!;
        expect(_on(danger.backgroundColor), c.error);
        expect(_on(danger.shape), const StadiumBorder());
        expect(_on(danger.minimumSize), const Size(0, 46));
      });
    });

    test('$name dialogs and menus read as the design', () {
      _expectOverlays(theme);
    });

    test(
      '$name chips, tabs, switches, checkboxes, sliders and progress read as the design',
      () {
        _expectControls(theme);
      },
    );

    group('$name typography', () {
      test(
        'titles read in the brush and the rest in Geist, 500 or 600, at 13, 15, 17 or 24',
        () {
          _expectTypography(theme);
        },
      );

      test(
        'the theme and the component text styles fall back to Noto Sans',
        () {
          expect(theme.textTheme.bodyMedium!.fontFamilyFallback, [_noto]);
          expect(theme.tabBarTheme.labelStyle!.fontFamilyFallback, [_noto]);
          expect(theme.tabBarTheme.unselectedLabelStyle!.fontFamilyFallback, [
            _noto,
          ]);
          expect(theme.chipTheme.labelStyle!.fontFamilyFallback, [_noto]);
          expect(theme.listTileTheme.titleTextStyle!.fontFamilyFallback, [
            _noto,
          ]);
          expect(theme.listTileTheme.subtitleTextStyle!.fontFamilyFallback, [
            _noto,
          ]);
          expect(theme.chipTheme.secondaryLabelStyle!.fontFamilyFallback, [
            _noto,
          ]);
          expect(theme.primaryTextTheme.bodyMedium!.fontFamilyFallback, [
            _noto,
          ]);
          expect(_on(theme.popupMenuTheme.labelTextStyle)!.fontFamilyFallback, [
            _noto,
          ]);
          expect(
            _on(theme.menuButtonTheme.style!.textStyle)!.fontFamilyFallback,
            [_noto],
          );
          if (theme.brightness == Brightness.light) {
            expect(
              _on(theme.textButtonTheme.style!.textStyle)!.fontFamilyFallback,
              [_noto],
            );
            expect(
              theme
                  .navigationRailTheme
                  .selectedLabelTextStyle!
                  .fontFamilyFallback,
              [_noto],
            );
          }
        },
      );

      test('app bar and dialog titles read in the brush at 28', () {
        _expectBrushTitles(theme);
      });
    });
  }

  test(
    'the font manifest ships Geist in 500 and 600 and Caveat Brush, not Montserrat or Plus Jakarta Sans',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      final families = manifest.map((f) => (f as Map)['family']).toSet();
      expect(families, containsAll([_sans, _brush]));
      expect(families, isNot(contains('PlusJakartaSans')));
      expect(families, isNot(contains('Montserrat')));
      final geist =
          manifest.firstWhere((f) => (f as Map)['family'] == _sans) as Map;
      final weights = (geist['fonts'] as List).map((f) => (f as Map)['weight']);
      expect(weights, unorderedEquals([500, 600]));
    },
  );

  group('lightTheme component geometry reads from tokens', () {
    final theme = AppTheme.lightTheme;

    test('radii map to RadiusScale', () {
      _expectComponentRadiiFromTokens(theme);
    });

    test('button and input padding map to SpacingScale', () {
      _expectPaddingFromTokens(theme);
    });

    test('representative resolved opacity maps to OpacityScale', () {
      expect(theme.cardTheme.shadowColor!.a, closeTo(OpacityScale.o06, 0.001));
    });
  });

  group('darkTheme component geometry reads from tokens', () {
    final theme = AppTheme.darkTheme;

    test('radii map to RadiusScale', () {
      _expectComponentRadiiFromTokens(theme);
    });

    test('button and input padding map to SpacingScale', () {
      _expectPaddingFromTokens(theme);
    });

    test('representative resolved opacity maps to OpacityScale', () {
      expect(theme.cardTheme.shadowColor!.a, closeTo(OpacityScale.o40, 0.001));
    });
  });

  testWidgets('light theme mounts a MaterialApp without exceptions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme mounts a MaterialApp without exceptions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('letters Geist lacks', () {
    setUpAll(() async {
      for (final (family, files) in const [
        ('Geist', ['Geist-Medium.ttf', 'Geist-SemiBold.ttf']),
        (_noto, ['NotoSans-Medium.ttf', 'NotoSans-SemiBold.ttf']),
      ]) {
        final loader = FontLoader(family);
        for (final file in files) {
          loader.addFont(rootBundle.load('assets/fonts/$file'));
        }
        await loader.load();
      }
    });

    for (final weight in [FontWeight.w500, FontWeight.w600]) {
      TextStyle body() => AppTheme.lightTheme.textTheme.bodyMedium!.copyWith(
        fontWeight: weight,
      );

      testWidgets('paint like Noto Sans at $weight', (tester) async {
        final noto = body().copyWith(
          fontFamily: _noto,
          fontFamilyFallback: const <String>[],
        );

        final themed = await _paint(tester, body(), _lettersGeistLacks);
        final direct = await _paint(tester, noto, _lettersGeistLacks);

        expect(themed, direct);
      });

      for (final (base, mark) in const [
        ('ɛ', '\u0301'),
        ('ɔ', '\u0300'),
        ('n', '\u0329'),
        ('e', '\u0331'),
      ]) {
        testWidgets('$base with mark U+${mark.codeUnitAt(0).toRadixString(16)} '
            'paints like Noto Sans at $weight', (tester) async {
          final noto = body().copyWith(
            fontFamily: _noto,
            fontFamilyFallback: const <String>[],
          );
          final geist = body().copyWith(
            fontFamily: _sans,
            fontFamilyFallback: const <String>[],
          );

          final themed = await _paint(tester, body(), '$base$mark');
          final direct = await _paint(tester, noto, '$base$mark');

          expect(themed, direct);
          expect(themed, isNot(await _paint(tester, geist, '$base$mark')));
          expect(themed, isNot(await _paint(tester, body(), base)));
        });
      }

      testWidgets('text Geist already draws paints as Geist at $weight', (
        tester,
      ) async {
        final geist = body().copyWith(
          fontFamily: _sans,
          fontFamilyFallback: const <String>[],
        );

        final themed = await _paint(tester, body(), _geistText);
        final direct = await _paint(tester, geist, _geistText);

        expect(themed, direct);
      });

      testWidgets('s with a dot below paints like Geist at $weight', (
        tester,
      ) async {
        final geist = body().copyWith(
          fontFamily: _sans,
          fontFamilyFallback: const <String>[],
        );

        final themed = await _paint(tester, body(), _dotted);
        final direct = await _paint(tester, geist, _dotted);

        expect(themed, direct);
      });
    }
  });
}

Future<Uint8List> _paint(
  WidgetTester tester,
  TextStyle style,
  String text,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: 240,
            height: 40,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(text, style: style),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  return bytes!.buffer.asUint8List();
}
