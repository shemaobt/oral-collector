import '../../../core/errors/app_exception.dart';
import '../../../l10n/app_localizations.dart';

typedef EntranceFailure = ({String title, String body});

EntranceFailure entranceFailure(Object error, AppLocalizations l10n) =>
    switch (error) {
      UnauthorizedException() => (
        title: l10n.auth_failCredentialsTitle,
        body: l10n.auth_failCredentialsBody,
      ),
      NetworkException() => (
        title: l10n.auth_failNetworkTitle,
        body: l10n.auth_failNetworkBody,
      ),
      TimeoutException() => (
        title: l10n.auth_failTimeoutTitle,
        body: l10n.auth_failTimeoutBody,
      ),
      _ => (title: l10n.auth_failOtherTitle, body: l10n.auth_failOtherBody),
    };
