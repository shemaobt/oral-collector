import 'package:flutter/material.dart';

import '../../../../core/theme/genre_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_choice.dart';
import '../../../../shared/widgets/app_data_row.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_link.dart';
import '../../../../shared/widgets/app_row.dart';
import '../../../../shared/widgets/app_share_bar.dart';
import '../../../../shared/widgets/app_switch.dart';
import '../../../../shared/widgets/app_table.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/person_row.dart';
import '../../../../shared/widgets/progress_beads.dart';
import '../../../../shared/widgets/row_group.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_tile.dart';
import '../../../../shared/widgets/todo_mark.dart';
import '../../../../shared/widgets/upload_status_badge.dart';
import '../../../../shared/widgets/user_avatar.dart';

void _nothing() {}

void _ignore(bool _) {}

class KitLists extends StatelessWidget {
  const KitLists({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s24,
      children: [
        _Recordings(),
        _Settings(),
        _Headers(),
        _Choosers(),
        _People(),
        _Numbers(),
      ],
    );
  }
}

Widget _genre(Sign sign, DiscTone tone) =>
    AppDisc(size: DiscSize.medium, tone: tone, child: BrushSign(sign));

class _Recordings extends StatelessWidget {
  const _Recordings();

  @override
  Widget build(BuildContext context) {
    return RowGroup(
      children: [
        AppRow(
          title: 'Chegada da família ao rio',
          lead: _genre(Sign.book, DiscTone.g1),
          detailLead: 'Dona Iraci',
          detail: '3:12 · há 2 h',
          state: const UploadStatusBadge(status: 'uploaded'),
        ),
        AppRow(
          title: 'Canto de roda',
          lead: _genre(Sign.music, DiscTone.g2),
          detailLead: 'Seu Joaquim',
          detail: '5:05 · hoje',
          state: const UploadStatusBadge(status: 'uploading', percent: 42),
          below: const ProgressBeads(percent: 42),
        ),
        AppRow(
          title: 'Receita do pinhão assado',
          lead: _genre(Sign.clipboard, DiscTone.g3),
          detailLead: 'Dona Teresa',
          detail: '4:20 · hoje',
          state: const UploadStatusBadge(status: 'local'),
        ),
        AppRow(
          title: '23 nov, 14:32',
          lead: _genre(Sign.tag, DiscTone.resting),
          detail: 'Sem narrador · 1:48 · agora',
          state: const TodoMark(label: 'Falta ficha'),
        ),
        AppRow(
          title: 'Fala do cacique na assembleia',
          lead: _genre(Sign.speak, DiscTone.g4),
          detailLead: 'Seu Antônio',
          detail: '8:02 · 28 out',
          state: const UploadStatusBadge(status: 'failed'),
        ),
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: SpacingScale.s16,
      runSpacing: SpacingScale.s16,
      children: [_SettingRows(), _DataRows()],
    );
  }
}

class _SettingRows extends StatelessWidget {
  const _SettingRows();

  @override
  Widget build(BuildContext context) {
    return const RowGroup(
      children: [
        AppRow(
          kind: AppRowKind.setting,
          title: 'Idioma do app',
          lead: BrushSign(Sign.globe),
          detail: 'Português',
          state: BrushSign(Sign.next),
        ),
        AppRow(
          kind: AppRowKind.setting,
          title: 'Enviar só no Wi-Fi',
          lead: BrushSign(Sign.up),
          state: AppSwitch(on: true, onChanged: _ignore),
        ),
        AppRow(
          kind: AppRowKind.setting,
          title: 'Sair',
          lead: BrushSign(Sign.logout),
          destructive: true,
        ),
      ],
    );
  }
}

class _DataRows extends StatelessWidget {
  const _DataRows();

  @override
  Widget build(BuildContext context) {
    return const RowGroup(
      children: [
        AppDataRow(label: 'Duração', value: '3:12'),
        AppDataRow(label: 'Gravado em', value: '12 nov 2026, 14:32'),
        AppDataRow(label: 'Gravado por', value: 'Marta Souza'),
        AppDataRow(label: 'Tamanho', value: '4,2 MB · M4A'),
      ],
    );
  }
}

class _Headers extends StatelessWidget {
  const _Headers();

  static const _hours = [
    (Sign.book, DiscTone.g1, 'Narrativa', 310.0, '5 h 10 min'),
    (Sign.music, DiscTone.g2, 'Poético', 120.0, '2 h'),
    (Sign.clipboard, DiscTone.g3, 'Instrucional', 190.0, '3 h 10 min'),
    (Sign.speak, DiscTone.g4, 'Discurso', 50.0, '50 min'),
  ];

  @override
  Widget build(BuildContext context) {
    final tones = GenreColors.of(context).tones;
    return Column(
      children: [
        const SectionHeader(
          title: 'Últimas gravações',
          trailing: AppLink(label: 'Ver todas', onPressed: _nothing),
        ),
        RowGroup(
          children: [
            AppRow(
              title: 'Chegada da família ao rio',
              lead: _genre(Sign.book, DiscTone.g1),
              detailLead: 'Dona Iraci',
              detail: '3:12 · há 2 h',
              state: const UploadStatusBadge(status: 'uploaded'),
            ),
          ],
        ),
        const SectionHeader(title: 'Gêneros', trailing: Text('11 h 10 min')),
        RowGroup(
          children: [
            AppShareBar(
              parts: [
                for (var i = 0; i < _hours.length; i++)
                  AppSharePart(_hours[i].$4, tones[i].disc),
              ],
            ),
            for (final (sign, tone, name, _, time) in _hours)
              AppRow(
                kind: AppRowKind.setting,
                title: name,
                lead: AppDisc(
                  size: DiscSize.small,
                  tone: tone,
                  child: BrushSign(sign),
                ),
                detail: time,
              ),
          ],
        ),
      ],
    );
  }
}

class _Choosers extends StatelessWidget {
  const _Choosers();

  @override
  Widget build(BuildContext context) {
    return const RowGroup(
      children: [
        AppRow(
          kind: AppRowKind.setting,
          title: 'Kaingang · Rute',
          lead: AppChoice(chosen: true, onChosen: _nothing),
          detail: 'Kaingang',
        ),
        AppRow(
          kind: AppRowKind.setting,
          title: 'Guarani · Jonas',
          lead: AppChoice(chosen: false, onChosen: _nothing),
          detail: 'Guarani',
        ),
        AppRow(
          title: 'Dona Iraci',
          lead: UserAvatar(radius: 16, displayName: 'Dona Iraci'),
          detail: '14 gravações',
          state: BrushSign(Sign.next),
        ),
      ],
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s16,
      children: [
        Wrap(
          spacing: SpacingScale.s12,
          children: [
            StatTile(value: '128', label: 'gravações'),
            StatTile(value: '12:40', label: 'gravado'),
            StatTile(
              value: '6',
              label: 'sem ficha',
              hot: true,
              opens: true,
              onTap: _nothing,
            ),
          ],
        ),
        AppTable(
          columns: [
            AppTableColumn.share('Projeto', 2),
            AppTableColumn.share('Idioma', 2),
            AppTableColumn.fixed('Gravações', 96, end: true),
          ],
          rows: [
            AppTableRow(
              cells: [Text('Kaingang · Rute'), Text('Kaingang'), Text('128')],
            ),
            AppTableRow(
              cells: [Text('Terena · Atos'), Text('Terena'), Text('41')],
            ),
          ],
        ),
      ],
    );
  }
}

class _People extends StatelessWidget {
  const _People();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        PersonRow(
          name: 'Seu Joaquim',
          initials: 'SJ',
          place: 'Nonoai',
          chosen: true,
          onTap: _nothing,
        ),
        PersonRow(
          name: 'Dona Iraci',
          initials: 'DI',
          place: 'Rio da Várzea',
          onTap: _nothing,
        ),
        PersonRow(name: 'Seu Jorge', initials: 'SJ', onTap: _nothing),
      ],
    );
  }
}
