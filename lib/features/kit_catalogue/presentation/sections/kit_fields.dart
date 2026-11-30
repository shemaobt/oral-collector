import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_active_filter.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_filter_choice.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_option.dart';
import '../../../../shared/widgets/app_password_field.dart';
import '../../../../shared/widgets/app_selector.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/app_tick.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/step_dots.dart';

void _nothing() {}

void _ignore(bool _) {}

class KitFields extends StatelessWidget {
  const KitFields({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s24,
      children: [_Fields(), _Marks(), _Options(), _Filters(), _BigChoices()],
    );
  }
}

class _Fields extends StatefulWidget {
  const _Fields();

  @override
  State<_Fields> createState() => _FieldsState();
}

class _FieldsState extends State<_Fields> {
  final _filled = TextEditingController(text: 'Chegada da família ao rio');
  final _wrong = TextEditingController(text: 'marta@');
  final _off = TextEditingController(text: 'Kaingang');
  final _password = TextEditingController(text: '12345678');

  @override
  void dispose() {
    _filled.dispose();
    _wrong.dispose();
    _off.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: SpacingScale.s12,
      children: [
        const AppField(
          label: 'Vazio',
          hint: 'Ex.: Seu Joaquim lembra a mudança',
        ),
        AppField(label: 'Preenchido', controller: _filled),
        AppField(
          label: 'Com erro',
          controller: _wrong,
          errorText: 'Escreva o e-mail inteiro, com o que vem depois do @.',
        ),
        AppField(label: 'Desligado', controller: _off, enabled: false),
        const AppField(
          label: 'Busca',
          hint: 'Buscar',
          prefixIcon: BrushSign(Sign.search, size: 20),
        ),
        AppPasswordField(
          hint: 'Senha',
          controller: _password,
          validator: (_) => null,
        ),
        const AppField(
          label: 'Texto longo',
          hint: 'Do que trata esta gravação',
          minLines: 3,
          maxLines: 5,
        ),
      ],
    );
  }
}

class _Marks extends StatelessWidget {
  const _Marks();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: SpacingScale.s24,
      runSpacing: SpacingScale.s16,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SpacingScale.s16,
          children: [
            AppTick(
              marked: true,
              onChanged: _ignore,
              label: 'Li e aceito os termos',
            ),
            AppTick(
              marked: false,
              onChanged: _ignore,
              label: 'Lembrar de mim neste aparelho',
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.of(context).card,
            borderRadius: BorderRadius.circular(RadiusScale.r24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SpacingScale.s16),
            child: SizedBox(
              width: 260,
              child: Column(
                spacing: SpacingScale.s12,
                children: [
                  const AppChoice(
                    chosen: true,
                    onChosen: _nothing,
                    label: 'Padrão do aparelho',
                  ),
                  const AppChoice(
                    chosen: false,
                    onChosen: _nothing,
                    label: 'Fone com fio',
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Enviar só no Wi-Fi',
                          style: text.bodyLarge,
                        ),
                      ),
                      const AppSwitch(on: true, onChanged: _ignore),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SpacingScale.s12,
          children: [
            Row(
              spacing: SpacingScale.s8,
              children: [
                const AppSwitch(on: true, onChanged: _ignore),
                Text('Ligado', style: text.bodyLarge),
              ],
            ),
            Row(
              spacing: SpacingScale.s8,
              children: [
                const AppSwitch(on: false, onChanged: _ignore),
                Text('Desligado', style: text.bodyLarge),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Options extends StatelessWidget {
  const _Options();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: SpacingScale.s12,
      children: [
        AppOption(
          title: 'Informal',
          explanation: 'Conversa do dia a dia',
          selected: true,
          onTap: _nothing,
        ),
        AppOption(
          title: 'Formal / Oficial',
          explanation: 'Fala pública ou cerimônia',
          selected: false,
          onTap: _nothing,
        ),
        AppOption(title: 'Cerimonial', selected: false, onTap: _nothing),
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s16,
      children: [
        AppSelector(
          labels: ['Tudo', 'Falta algo · 9', 'Esperando · 3'],
          selectedIndex: 0,
          onChanged: _ignoreIndex,
        ),
        const Wrap(
          spacing: SpacingScale.s12,
          runSpacing: SpacingScale.s12,
          children: [
            AppFilterChoice(label: 'Falta algo', chosen: true, onTap: _nothing),
            AppFilterChoice(
              label: 'Esperando envio',
              chosen: false,
              onTap: _nothing,
            ),
            AppFilterChoice(label: 'Enviadas', chosen: false, onTap: _nothing),
          ],
        ),
        const Wrap(
          spacing: SpacingScale.s12,
          runSpacing: SpacingScale.s12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppActiveFilter(name: 'Narrativa', onRemove: _nothing),
            AppActiveFilter(name: 'Dona Iraci', onRemove: _nothing),
            AppLink(label: 'Limpar', onPressed: _nothing),
          ],
        ),
      ],
    );
  }
}

void _ignoreIndex(int _) {}

class _BigChoices extends StatelessWidget {
  const _BigChoices();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: SpacingScale.s16,
      children: [
        BigChoiceRow(
          choices: [
            BigChoice.person(
              label: 'Maria Silva',
              initials: 'MS',
              chosen: true,
              onTap: _nothing,
            ),
            BigChoice.person(
              label: 'João',
              initials: 'JO',
              chosen: false,
              onTap: _nothing,
            ),
            BigChoice.person(
              label: 'Ana Paula Souza',
              initials: 'AS',
              chosen: false,
              onTap: _nothing,
            ),
            BigChoice.person(label: 'Outro', chosen: false, onTap: _nothing),
          ],
        ),
        BigChoiceRow(
          choices: [
            BigChoice.genre(
              label: 'Narrativa',
              sign: Sign.mic,
              chosen: true,
              onTap: _nothing,
            ),
            BigChoice.genre(
              label: 'Canto',
              sign: Sign.play,
              chosen: false,
              onTap: _nothing,
            ),
            BigChoice.genre(
              label: 'Conversa',
              sign: Sign.person,
              chosen: false,
              onTap: _nothing,
            ),
            BigChoice.genre(
              label: 'Outro',
              sign: Sign.plus,
              chosen: false,
              onTap: _nothing,
            ),
          ],
        ),
        StepDots(step: 3, count: 5, semanticLabel: 'Passo 3 de 5'),
      ],
    );
  }
}
