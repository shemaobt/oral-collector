import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/widgets/app_switch.dart';
import '../../../shared/widgets/section_header.dart';
import 'sections/kit_colors.dart';
import 'sections/kit_discs.dart';
import 'sections/kit_fields.dart';
import 'sections/kit_frame.dart';
import 'sections/kit_lists.dart';
import 'sections/kit_notices.dart';
import 'sections/kit_signs.dart';
import 'sections/kit_sound.dart';

class KitSection {
  const KitSection(this.title, this.body);

  final String title;
  final Widget body;
}

const kitSections = <KitSection>[
  KitSection('Cores e letras', KitColors()),
  KitSection('Sinais e números, a pincel', KitSigns()),
  KitSection('Discos e botões', KitDiscs()),
  KitSection('Campos e escolhas', KitFields()),
  KitSection('Listas, cartões e números', KitLists()),
  KitSection('Avisos e estados', KitNotices()),
  KitSection('Som: ouvir, gravar e cortar', KitSound()),
  KitSection('Moldura: topo, barra, folha e web', KitFrame()),
];

class KitCatalogueScreen extends StatefulWidget {
  const KitCatalogueScreen({super.key});

  @override
  State<KitCatalogueScreen> createState() => _KitCatalogueScreenState();
}

class _KitCatalogueScreenState extends State<KitCatalogueScreen> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(SpacingScale.s16),
            children: [
              _Header(
                dark: _dark,
                onChanged: (value) => setState(() => _dark = value),
              ),
              for (final section in kitSections) ...[
                const SizedBox(height: SpacingScale.s24),
                SectionHeader(title: section.title),
                const SizedBox(height: SpacingScale.s12),
                section.body,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dark, required this.onChanged});

  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Catálogo do kit',
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
        Text('Escuro', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(width: SpacingScale.s8),
        AppSwitch(on: dark, onChanged: onChanged),
      ],
    );
  }
}
