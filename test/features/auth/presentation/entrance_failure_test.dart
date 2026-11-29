import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/features/auth/presentation/entrance_failure.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('pt'));

  final cases = <String, (Object, String, String)>{
    'a 401': (
      const UnauthorizedException(),
      'E-mail ou senha inválidos.',
      'Tente novamente.',
    ),
    'no connection': (
      const NetworkException(),
      'Não foi possível acessar o servidor.',
      'Verifique sua conexão com a internet e tente novamente.',
    ),
    'a timeout': (
      const TimeoutException(),
      'A solicitação expirou.',
      'Verifique sua conexão e tente novamente.',
    ),
    'a 500': (
      const ServerException(statusCode: 500, code: 'server_500'),
      'Algo deu errado.',
      'Tente novamente mais tarde.',
    ),
    'a body that cannot be read': (
      const ParseException(field: 'tokens', expected: 'Map'),
      'Algo deu errado.',
      'Tente novamente mais tarde.',
    ),
  };

  cases.forEach((name, row) {
    final (error, title, body) = row;
    test('$name reads «$title» «$body»', () {
      expect(entranceFailure(error, l10n), (title: title, body: body));
    });
  });

  final signupCases = <String, (Object, String, String?)>{
    'a 400': (
      const ValidationException(code: 'client_400', statusCode: 400),
      'Não foi possível criar sua conta.',
      'Verifique seus dados e tente novamente.',
    ),
    'a 422': (
      const ValidationException(code: 'client_422', statusCode: 422),
      'Não foi possível criar sua conta.',
      'Verifique seus dados e tente novamente.',
    ),
    'a 409': (
      const ConflictException(),
      'Já existe uma conta com este e-mail.',
      null,
    ),
    'no connection': (
      const NetworkException(),
      'Não foi possível acessar o servidor.',
      'Verifique sua conexão com a internet e tente novamente.',
    ),
    'a timeout': (
      const TimeoutException(),
      'A solicitação expirou.',
      'Verifique sua conexão e tente novamente.',
    ),
    'a 500': (
      const ServerException(statusCode: 500, code: 'server_500'),
      'Algo deu errado.',
      'Tente novamente mais tarde.',
    ),
  };

  signupCases.forEach((name, row) {
    final (error, title, body) = row;
    test('on sign-up $name reads «$title» «$body»', () {
      expect(signupFailure(error, l10n), (title: title, body: body));
    });
  });

  test('on the new password screen a 401 reads «Este link não vale mais» '
      '«Ele venceu ou já foi usado.»', () {
    expect(resetFailure(const UnauthorizedException(), l10n), (
      title: 'Este link não vale mais',
      body: 'Ele venceu ou já foi usado.',
    ));
  });
}
