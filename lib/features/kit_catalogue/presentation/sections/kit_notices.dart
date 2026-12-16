import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/app_word_button.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/needs_you_block.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../../shared/widgets/quiet_line.dart';
import '../../../../shared/widgets/screen_tip.dart';
import '../../../../shared/widgets/status_banner.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../../shared/widgets/todo_mark.dart';
import '../kit_item.dart';

const double _wide = 168;

void _nothing() {}

class KitNotices extends StatelessWidget {
  const KitNotices({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s24,
      children: [_Signs(), _Empty(), _Banners(), _Floating(), _Progress()],
    );
  }
}

class _Signs extends StatelessWidget {
  const _Signs();

  static const _signs = <(Sign, DiscTone, String)>[
    (Sign.micOff, DiscTone.failed, 'Microfone recusado'),
    (Sign.info, DiscTone.failed, 'Precisa de você'),
    (Sign.offline, DiscTone.resting, 'Sem internet'),
    (Sign.up, DiscTone.working, 'Enviando'),
    (Sign.device, DiscTone.resting, 'No aparelho'),
    (Sign.seal, DiscTone.resting, 'Enviada'),
  ];

  @override
  Widget build(BuildContext context) {
    return KitWrap(
      children: [
        for (final (sign, tone, name) in _signs)
          KitItem(
            label: name,
            child: AppDisc(
              size: DiscSize.sign,
              tone: tone,
              child: BrushSign(sign),
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 280,
      child: EmptyState.sign(
        sign: Sign.mic,
        title: 'Ainda não tem gravações neste projeto.',
        action: AppButton(label: 'Gravar', onPressed: _nothing, sign: Sign.mic),
      ),
    );
  }
}

class _Banners extends StatelessWidget {
  const _Banners();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: SpacingScale.s12,
      children: [
        StatusBanner(
          sign: Sign.info,
          text: 'A gravação continuou em segundo plano.',
        ),
        StatusBanner(
          sign: Sign.device,
          tone: StatusBannerTone.attention,
          title: 'Pouco espaço.',
          text: 'Cabem cerca de 4 minutos.',
        ),
        StatusBanner(
          sign: Sign.info,
          tone: StatusBannerTone.failed,
          title: 'Não deu para salvar.',
          text: 'Tente de novo.',
        ),
        StatusBanner(
          sign: Sign.offline,
          text: 'Sem internet. O envio continua quando voltar.',
        ),
        NeedsYouBlock(
          title: 'Precisa de você',
          text: 'Já existe uma gravação com esse nome.',
          action: AppButton(
            label: 'Trocar o nome',
            onPressed: _nothing,
            sign: Sign.pencil,
          ),
        ),
        QuietLine(
          sign: Sign.offline,
          text: '3 esperando internet',
          opens: true,
        ),
      ],
    );
  }
}

class _Floating extends StatelessWidget {
  const _Floating();

  void _question(BuildContext context) => showAppQuestion<void>(
    context: context,
    title: 'Excluir de todos os lugares?',
    message: 'Não dá para desfazer.',
    actionsBuilder: (c) => [
      AppWordButton(label: 'Cancelar', onPressed: () => Navigator.pop(c)),
      AppButton(
        label: 'Excluir',
        tone: HandCutButtonTone.danger,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.pop(c),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SpacingScale.s12,
      runSpacing: SpacingScale.s12,
      children: [
        AppButton(
          label: 'Aviso rápido',
          tone: HandCutButtonTone.quiet,
          onPressed: () => showQuickNotice(
            context,
            'Gravação salva',
            sign: Sign.check,
            action: const QuickNoticeAction.undo(_nothing),
          ),
        ),
        AppButton(
          label: 'Aviso que falhou',
          tone: HandCutButtonTone.quiet,
          onPressed: () => showQuickNotice(
            context,
            'Escolha um arquivo M4A, como o original.',
            tone: QuickNoticeTone.failed,
            sign: Sign.info,
          ),
        ),
        AppButton(
          label: 'Pergunta',
          tone: HandCutButtonTone.quiet,
          onPressed: () => _question(context),
        ),
        const _Tip(),
      ],
    );
  }
}

class _Tip extends StatefulWidget {
  const _Tip();

  @override
  State<_Tip> createState() => _TipState();
}

class _TipState extends State<_Tip> {
  bool _due = false;

  @override
  Widget build(BuildContext context) {
    return ScreenTip(
      due: _due,
      sign: Sign.mic,
      title: 'Grave por aqui',
      message: 'Toque no microfone. A gravação começa depois do 3, 2, 1.',
      button: 'Entendi',
      onClosed: () => setState(() => _due = false),
      child: AppButton(
        label: 'Dica',
        tone: HandCutButtonTone.quiet,
        onPressed: () => setState(() => _due = true),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: SpacingScale.s24,
          runSpacing: SpacingScale.s16,
          children: [
            KitItem(
              label: 'Enviando 42%',
              width: _wide,
              child: ProgressBeads(percent: 42),
            ),
            KitItem(
              label: 'Enviada',
              width: _wide,
              child: ProgressBeads(percent: 100),
            ),
            KitItem(
              label: 'Por fazer',
              width: _wide,
              child: TodoMark(label: 'Falta ficha'),
            ),
          ],
        ),
        SizedBox(height: SpacingScale.s16),
        KitItem(
          label: 'Carregando',
          width: double.infinity,
          child: StillRows(),
        ),
      ],
    );
  }
}
