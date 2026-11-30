import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/genre_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_number.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../kit_item.dart';

class KitColors extends StatelessWidget {
  const KitColors({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitWrap(
          children: [
            _swatch(c.background, 'Página', ring: c.border),
            _swatch(c.card, 'Cartão', ring: c.border),
            _swatch(c.pale, 'Claro'),
            _swatch(c.foreground, dark ? 'Creme' : 'Tinta'),
            _swatch(c.secondary, 'Apagado'),
          ],
        ),
        const SizedBox(height: SpacingScale.s24),
        KitWrap(
          children: [
            _swatch(c.mic, 'Tijolo'),
            _swatch(c.accent, 'Telha'),
            if (!dark) _swatch(c.error, 'Terracota'),
            _swatch(c.soft, 'Terracota clara'),
            _swatch(c.info, 'Azul-verde'),
            _swatch(c.clay, 'Argila'),
            if (dark) _swatch(c.sand, 'Areia'),
          ],
        ),
        const SizedBox(height: SpacingScale.s24),
        const _Genres(),
        const SizedBox(height: SpacingScale.s24),
        const _PrintedShadows(),
        const SizedBox(height: SpacingScale.s24),
        const _Letters(),
      ],
    );
  }

  Widget _swatch(Color color, String name, {Color? ring}) => KitItem(
    label: name,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: ring == null ? null : Border.all(color: ring),
      ),
      child: const SizedBox.square(dimension: 56),
    ),
  );
}

class _Genres extends StatelessWidget {
  const _Genres();

  static const _genres = [
    (Sign.book, 'Narrativa'),
    (Sign.music, 'Poético'),
    (Sign.clipboard, 'Instrucional'),
    (Sign.speak, 'Discurso'),
  ];

  @override
  Widget build(BuildContext context) {
    final tones = GenreColors.of(context).tones;
    return KitWrap(
      children: [
        for (var i = 0; i < _genres.length; i++)
          KitItem(
            label: _genres[i].$2,
            child: AppDisc(
              size: DiscSize.large,
              tone: DiscTone.values[DiscTone.g1.index + i],
              child: BrushSign(_genres[i].$1, color: tones[i].onDisc),
            ),
          ),
      ],
    );
  }
}

class _PrintedShadows extends StatelessWidget {
  const _PrintedShadows();

  @override
  Widget build(BuildContext context) {
    return const KitWrap(
      children: [
        KitItem(
          label: 'sob a ação',
          child: AppDisc(
            size: DiscSize.large,
            tone: DiscTone.action,
            pressable: true,
            child: BrushSign(Sign.play),
          ),
        ),
        KitItem(
          label: 'sob o descanso',
          child: AppDisc(
            size: DiscSize.large,
            pressable: true,
            child: BrushSign(Sign.filter),
          ),
        ),
        KitItem(
          label: 'sob o microfone',
          child: AppDisc(
            size: DiscSize.large,
            tone: DiscTone.record,
            pressable: true,
            child: BrushSign(Sign.mic),
          ),
        ),
      ],
    );
  }
}

class _Letters extends StatelessWidget {
  const _Letters();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gravações', style: text.displayMedium),
        Text('Últimas gravações', style: text.headlineLarge),
        Text('Kaingang · Rute', style: text.headlineSmall),
        Text('Chegada da família ao rio', style: text.bodyLarge),
        Text('Dona Iraci · 3:12 · há 2 h', style: text.bodySmall),
        Text('Descrição', style: text.labelMedium),
        Row(
          children: [
            const BrushNumber('2', height: 56),
            const SizedBox(width: SpacingScale.s12),
            Text('para salvar', style: text.bodyLarge),
          ],
        ),
      ],
    );
  }
}
