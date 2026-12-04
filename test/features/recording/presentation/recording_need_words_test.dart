import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/recording_row_state.dart';
import 'package:oral_collector/features/recording/presentation/recording_need_words.dart';
import 'package:oral_collector/l10n/app_localizations.dart';
import 'package:oral_collector/shared/widgets/brush_sign.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));

  group('each reason reads as the board says', () {
    (String, String, Sign?) expected(RecordingNeed need) => switch (need) {
      RecordingNeed.nameTaken => (
        'Já existe uma gravação com esse nome.',
        'Trocar o nome',
        Sign.pencil,
      ),
      RecordingNeed.descriptionTooShort => (
        'Escreva um pouco mais na descrição para enviar.',
        'Escrever descrição',
        Sign.pencil,
      ),
      RecordingNeed.sendStopped => (
        'O envio parou depois de várias tentativas.',
        'Tentar de novo',
        Sign.again,
      ),
      RecordingNeed.audioRefused => (
        'O projeto não aceitou o áudio.',
        'Tentar de novo',
        Sign.again,
      ),
      RecordingNeed.editedAudioRefused => (
        'O projeto não aceitou o áudio editado. O anterior continua no projeto.',
        'Tentar de novo',
        Sign.again,
      ),
      RecordingNeed.audioGone => (
        'O áudio desta gravação não está mais neste aparelho.',
        'Excluir',
        null,
      ),
      RecordingNeed.secondaryEqualsPrimary => (
        'A outra classificação é igual à principal.',
        'Tirar a outra',
        null,
      ),
      RecordingNeed.detailsNotSent || RecordingNeed.detailsForbidden => (
        'A mudança nos detalhes não foi enviada.',
        'Editar de novo',
        Sign.pencil,
      ),
    };
    for (final need in RecordingNeed.values) {
      test(need.name, () {
        final (word, sign) = needButton(pt, need.action);
        expect((needSentence(pt, need), word, sign), expected(need));
      });
    }
  });
}
