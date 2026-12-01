import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/profile/presentation/widgets/sign_out_warning.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

void main() {
  group('the sentence', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));
    const one =
        'Ela fica guardada aqui e só segue quando você entrar de novo '
        'neste aparelho.';
    const many =
        'Elas ficam guardadas aqui e só seguem quando você entrar de '
        'novo neste aparelho.';

    for (final (unsent, unsaved, sentence) in [
      (1, 0, '1 gravação ainda não foi enviada. $one'),
      (2, 0, '2 gravações ainda não foram enviadas. $many'),
      (0, 1, '1 gravação ainda não foi salva. $one'),
      (0, 2, '2 gravações ainda não foram salvas. $many'),
      (1, 1, '1 gravação ainda não foi enviada e 1 não foi salva. $many'),
      (2, 1, '2 gravações ainda não foram enviadas e 1 não foi salva. $many'),
      (1, 2, '1 gravação ainda não foi enviada e 2 não foram salvas. $many'),
      (
        3,
        2,
        '3 gravações ainda não foram enviadas e 2 não foram salvas. $many',
      ),
    ]) {
      test('$unsent not sent, $unsaved not saved', () {
        expect(
          pendingOnDeviceMessage(l10n, unsent: unsent, unsaved: unsaved),
          sentence,
        );
      });
    }
  });
}
