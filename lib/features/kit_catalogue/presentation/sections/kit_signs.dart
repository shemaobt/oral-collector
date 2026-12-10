import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/brush_number.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../kit_item.dart';

class KitSigns extends StatelessWidget {
  const KitSigns({super.key});

  static const _signs = <(Sign, String, double)>[
    (Sign.home, 'Início', 0),
    (Sign.layers, 'Gravações', 0),
    (Sign.mic, 'Gravar', 0),
    (Sign.play, 'Ouvir', 0),
    (Sign.pause, 'Pausar', 0),
    (Sign.stop, 'Parar', 0),
    (Sign.back, 'Voltar', 0),
    (Sign.next, 'Abrir, seguir', 0),
    (Sign.plus, 'Novo', 0),
    (Sign.dots, 'Mais ações', 0),
    (Sign.search, 'Buscar', 0),
    (Sign.filter, 'Filtrar', 0),
    (Sign.import, 'Importar, baixar', 0),
    (Sign.file, 'Arquivo de áudio', 0),
    (Sign.up, 'Enviando', 0),
    (Sign.check, 'Feito, enviada', 0),
    (Sign.seal, 'Conferida', 0),
    (Sign.device, 'No aparelho', 0),
    (Sign.offline, 'Sem internet', 0),
    (Sign.info, 'Precisa de você', 0),
    (Sign.again, 'Tentar de novo', 0),
    (Sign.undo, 'Desfazer', 0),
    (Sign.pencil, 'Editar', 0),
    (Sign.scissors, 'Cortar', 0),
    (Sign.trash, 'Excluir', 0),
    (Sign.eraser, 'Limpeza', 0),
    (Sign.copy, 'Copiar', 0),
    (Sign.tag, 'Ficha', 0),
    (Sign.folder, 'Projeto', 0),
    (Sign.globe, 'Idioma', 0),
    (Sign.person, 'Pessoa', 0),
    (Sign.people, 'Equipe', 0),
    (Sign.personPlus, 'Convidar', 0),
    (Sign.camera, 'Foto', 0),
    (Sign.book, 'Narrativa', 0),
    (Sign.music, 'Poético', 0),
    (Sign.clipboard, 'Instrucional', 0),
    (Sign.speak, 'Discurso', 0),
    (Sign.micOff, 'Microfone recusado', 0),
    (Sign.calendar, 'Data', 0),
    (Sign.clock, 'Duração', 0),
    (Sign.mail, 'E-mail', 0),
    (Sign.lock, 'Senha', 0),
    (Sign.eye, 'Mostrar', 0),
    (Sign.eyeOff, 'Esconder', 0),
    (Sign.logout, 'Sair', 0),
    (Sign.shield, 'Administração', 0),
    (Sign.plus, 'Fechar', 0.125),
    (Sign.next, 'Abrir lista', 0.25),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitWrap(
          children: [
            for (final (sign, name, turns) in _signs)
              KitItem(
                label: name,
                child: BrushSign(sign, size: 28, turns: turns),
              ),
          ],
        ),
        const SizedBox(height: SpacingScale.s24),
        const BrushNumber('0123456789', height: 64),
        const SizedBox(height: SpacingScale.s12),
        const KitWrap(
          children: [
            KitItem(label: 'Gravando', child: BrushNumber('3:12', height: 40)),
          ],
        ),
      ],
    );
  }
}
