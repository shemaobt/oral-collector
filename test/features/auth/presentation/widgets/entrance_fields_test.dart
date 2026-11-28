import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/auth/presentation/widgets/entrance_fields.dart';
import 'package:oral_collector/l10n/app_localizations_pt.dart';

void main() {
  final pt = AppLocalizationsPt();

  group('email check', () {
    test('empty asks for the email', () {
      expect(checkEmail(pt, ''), 'Por favor, insira seu e-mail.');
    });

    test('a missing domain is invalid', () {
      expect(
        checkEmail(pt, 'marta@email'),
        'Por favor, insira um e-mail válido.',
      );
      expect(checkEmail(pt, 'marta@'), 'Por favor, insira um e-mail válido.');
    });

    test('a full address passes', () {
      expect(checkEmail(pt, 'marta@email.com'), isNull);
    });
  });

  group('password check', () {
    test('empty asks for the password', () {
      expect(checkPassword(pt, ''), 'Por favor, insira sua senha.');
    });

    test('7 characters are too short', () {
      expect(checkPassword(pt, '1234567'), 'Pelo menos 8 caracteres.');
    });

    test('8 characters pass', () {
      expect(checkPassword(pt, '12345678'), isNull);
    });
  });
}
