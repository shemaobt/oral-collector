import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_shell/floating_nav_bar.dart';
import '../../../../shared/widgets/app_shell/tab_item.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../../../shared/widgets/slab_card.dart';

void _nothing() {}

void _tapped(int _) {}

class KitFrame extends StatelessWidget {
  const KitFrame({super.key});

  static const _tabs = [
    TabItem(path: '/home', label: 'Início', sign: Sign.home),
    TabItem(path: '/record', label: 'Gravar', sign: Sign.mic),
    TabItem(path: '/recordings', label: 'Gravações', sign: Sign.layers),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        const ScreenHeader(
          title: 'Gravações',
          actions: [
            RoundButton.sign(
              sign: Sign.import,
              semanticLabel: 'Importar',
              onPressed: _nothing,
              tone: RoundButtonTone.resting,
            ),
            RoundButton.sign(
              sign: Sign.filter,
              semanticLabel: 'Filtrar',
              onPressed: _nothing,
              tone: RoundButtonTone.resting,
            ),
          ],
        ),
        const ScreenHeader(title: 'Detalhe', onBack: _nothing),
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
            builder: (c) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Trocar projeto'),
            ),
          ),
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
