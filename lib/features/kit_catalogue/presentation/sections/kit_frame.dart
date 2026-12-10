import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell/floating_nav_bar.dart';
import '../../../../shared/widgets/app_shell/tab_item.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/screen_foot.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/slab_card.dart';
import '../../../home/presentation/widgets/home_top.dart';

void _nothing() {}

void _tapped(int _) {}

class KitFrame extends StatelessWidget {
  const KitFrame({super.key});

  static const _projects = [
    ('Kaingang · Rute', 'Kaingang', true),
    ('Guarani · Jonas', 'Guarani', false),
  ];

  static const _tabs = [
    TabItem(path: '/home', label: 'Início', sign: Sign.home),
    TabItem(path: '/record', label: 'Gravar', sign: Sign.mic),
    TabItem(path: '/recordings', label: 'Gravações', sign: Sign.layers),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s24,
      children: [
        const ScreenHeader(
          title: 'Gravações',
          actions: [
            RoundButton.sign(
              sign: Sign.import,
              semanticLabel: 'Importar',
              onPressed: _nothing,
              size: RoundButtonSize.small,
              tone: RoundButtonTone.resting,
            ),
            RoundButton.sign(
              sign: Sign.filter,
              semanticLabel: 'Filtrar',
              onPressed: _nothing,
              size: RoundButtonSize.small,
              tone: RoundButtonTone.resting,
            ),
          ],
        ),
        const ScreenHeader(
          title: 'Detalhe',
          onBack: _nothing,
          actions: [
            RoundButton.sign(
              sign: Sign.dots,
              semanticLabel: 'Mais ações',
              onPressed: _nothing,
              size: RoundButtonSize.small,
              tone: RoundButtonTone.resting,
            ),
          ],
        ),
        const ScreenHeader(title: 'Novo narrador', onClose: _nothing),
        const HomeTop(
          projectName: 'Kaingang · Rute',
          displayName: 'Rute Silva',
          email: null,
          avatarUrl: null,
          onSwitchProject: _nothing,
          onOpenProfile: _nothing,
        ),
        FloatingNavBar(
          tabs: _tabs,
          selectedIndex: 0,
          onTabTapped: _tapped,
          colors: AppColors.of(context),
        ),
        AppButton(
          label: 'Abrir a folha',
          tone: HandCutButtonTone.quiet,
          onPressed: () => showAppSheet<void>(
            context: context,
            builder: (c) => Padding(
              padding: const EdgeInsets.all(SpacingScale.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: SpacingScale.s16,
                children: [
                  SectionHeader(
                    title: 'Trocar projeto',
                    trailing: RoundButton.sign(
                      sign: Sign.plus,
                      semanticLabel: 'Fechar',
                      onPressed: () => Navigator.pop(c),
                      size: RoundButtonSize.small,
                      tone: RoundButtonTone.onCard,
                      turns: 0.125,
                    ),
                  ),
                  RowGroup(
                    children: [
                      for (final (title, detail, chosen) in _projects)
                        AppRow(
                          kind: AppRowKind.setting,
                          title: title,
                          lead: AppChoice(chosen: chosen, onChosen: _nothing),
                          detail: detail,
                        ),
                    ],
                  ),
                  const SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'Novo projeto',
                      onPressed: _nothing,
                      sign: Sign.plus,
                      tone: HandCutButtonTone.quietOnCard,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const ScreenFoot(
          children: [AppButton(label: 'Novo narrador', onPressed: _nothing)],
        ),
        const ScreenFoot(
          shares: [5, 7],
          children: [
            AppButton(
              label: 'Cancelar',
              onPressed: _nothing,
              tone: HandCutButtonTone.quiet,
            ),
            AppButton(label: 'Tirar o trecho', onPressed: _nothing),
          ],
        ),
        const SlabCard(
          title: 'Falta fazer',
          rows: [
            SlabRow(count: 2, label: 'para salvar', action: 'Salvar'),
            SlabRow(count: 9, label: 'sem ficha completa', action: 'Completar'),
          ],
        ),
      ],
    );
  }
}
