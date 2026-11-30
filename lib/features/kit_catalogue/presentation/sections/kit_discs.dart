import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/record_button.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../kit_item.dart';

void _nothing() {}

class KitDiscs extends StatelessWidget {
  const KitDiscs({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Tones(),
        SizedBox(height: SpacingScale.s24),
        _Sizes(),
        SizedBox(height: SpacingScale.s24),
        _People(),
        SizedBox(height: SpacingScale.s24),
        _WordButtons(),
        SizedBox(height: SpacingScale.s24),
        _SmallButtons(),
        SizedBox(height: SpacingScale.s24),
        _FullWidth(),
        SizedBox(height: SpacingScale.s24),
        _OnCard(),
      ],
    );
  }
}

class _Tones extends StatelessWidget {
  const _Tones();

  @override
  Widget build(BuildContext context) {
    return const KitWrap(
      children: [
        KitItem(
          label: 'Em descanso',
          child: RoundButton.sign(
            sign: Sign.filter,
            semanticLabel: 'Filtrar',
            onPressed: _nothing,
            tone: RoundButtonTone.resting,
          ),
        ),
        KitItem(
          label: 'A ação da tela',
          child: RoundButton.sign(
            sign: Sign.play,
            semanticLabel: 'Ouvir',
            onPressed: _nothing,
          ),
        ),
        KitItem(
          label: 'Gravar',
          child: RecordButton(size: DiscSize.large),
        ),
        KitItem(
          label: 'Primeira vez: o anel chama',
          child: RecordButton(size: DiscSize.large, calling: true),
        ),
        KitItem(
          label: 'Gravando: traços de som',
          child: RecordButton(
            size: DiscSize.large,
            state: RecordButtonState.recording,
          ),
        ),
        KitItem(
          label: 'A máquina trabalha: argila',
          child: RoundButton.sign(
            sign: Sign.up,
            semanticLabel: 'Enviando',
            onPressed: _nothing,
            tone: RoundButtonTone.working,
          ),
        ),
        KitItem(
          label: 'Desligado: sem sombra',
          child: RoundButton.sign(
            sign: Sign.filter,
            semanticLabel: 'Filtrar',
            tone: RoundButtonTone.resting,
          ),
        ),
      ],
    );
  }
}

class _Sizes extends StatelessWidget {
  const _Sizes();

  @override
  Widget build(BuildContext context) {
    return KitWrap(
      children: [
        for (final size in [
          DiscSize.small,
          DiscSize.medium,
          DiscSize.large,
          DiscSize.big,
          DiscSize.huge,
        ])
          KitItem(
            label: '${size.diameter.round()}',
            child: AppDisc(
              size: size,
              tone: size.index < 2 ? DiscTone.resting : DiscTone.record,
              pressable: true,
              child: const BrushSign(Sign.mic),
            ),
          ),
      ],
    );
  }
}

class _WordButtons extends StatelessWidget {
  const _WordButtons();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: SpacingScale.s16,
      runSpacing: SpacingScale.s16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AppButton(label: 'Salvar', onPressed: _nothing),
        AppButton(
          label: 'Depois',
          onPressed: _nothing,
          tone: HandCutButtonTone.quiet,
        ),
        AppButton(label: 'Gravar', onPressed: _nothing, sign: Sign.mic),
        AppButton(
          label: 'Excluir',
          onPressed: _nothing,
          tone: HandCutButtonTone.danger,
        ),
        AppButton(label: 'Salvar', onPressed: null),
        AppWordButton(label: 'Descartar', onPressed: _nothing),
      ],
    );
  }
}

class _SmallButtons extends StatelessWidget {
  const _SmallButtons();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: SpacingScale.s16,
      runSpacing: SpacingScale.s16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AppButton(
          label: 'Trocar o nome',
          onPressed: _nothing,
          sign: Sign.pencil,
          size: HandCutButtonSize.small,
        ),
        AppButton(
          label: 'Novo projeto',
          onPressed: _nothing,
          sign: Sign.plus,
          tone: HandCutButtonTone.quiet,
          size: HandCutButtonSize.small,
        ),
        AppLink(label: 'Ver todas', onPressed: _nothing),
      ],
    );
  }
}

class _FullWidth extends StatelessWidget {
  const _FullWidth();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: AppButton(label: 'Entrar', onPressed: _nothing),
        ),
        SizedBox(height: SpacingScale.s12),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: 'Criar conta',
            onPressed: _nothing,
            tone: HandCutButtonTone.quiet,
          ),
        ),
      ],
    );
  }
}

class _People extends StatelessWidget {
  const _People();

  @override
  Widget build(BuildContext context) {
    return const KitWrap(
      children: [
        KitItem(
          label: 'Pessoa: iniciais',
          child: UserAvatar(radius: 22, displayName: 'Maria Silva'),
        ),
      ],
    );
  }
}

class _OnCard extends StatelessWidget {
  const _OnCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.of(context).card,
        borderRadius: BorderRadius.circular(RadiusScale.r24),
      ),
      child: const Padding(
        padding: EdgeInsets.all(SpacingScale.s16),
        child: Wrap(
          spacing: SpacingScale.s12,
          runSpacing: SpacingScale.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RoundButton.sign(
              sign: Sign.plus,
              semanticLabel: 'Fechar',
              onPressed: _nothing,
              size: RoundButtonSize.small,
              tone: RoundButtonTone.onCard,
              turns: 0.125,
            ),
            AppButton(
              label: 'Novo projeto',
              onPressed: _nothing,
              sign: Sign.plus,
              tone: HandCutButtonTone.quietOnCard,
              size: HandCutButtonSize.small,
            ),
            AppButton(
              label: 'Salvar',
              onPressed: _nothing,
              size: HandCutButtonSize.small,
            ),
          ],
        ),
      ),
    );
  }
}
