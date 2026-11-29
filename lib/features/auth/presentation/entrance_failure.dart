import 'package:flutter/widgets.dart';

import '../../../core/errors/app_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/arrive.dart';
import '../../../shared/widgets/brush_sign.dart';
import '../../../shared/widgets/status_banner.dart';

typedef EntranceFailure = ({String title, String? body});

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

EntranceFailure signupFailure(Object error, AppLocalizations l10n) =>
    switch (error) {
      ValidationException() => (
        title: l10n.auth_failSignupTitle,
        body: l10n.auth_failSignupBody,
      ),
      ConflictException() => (
        title: l10n.auth_failAccountExistsTitle,
        body: null,
      ),
      _ => entranceFailure(error, l10n),
    };

EntranceFailure resetFailure(Object error, AppLocalizations l10n) =>
    switch (error) {
      UnauthorizedException() => (
        title: l10n.auth_invalidResetLink,
        body: l10n.auth_invalidResetLinkMessage,
      ),
      _ => entranceFailure(error, l10n),
    };

class EntranceBand extends StatelessWidget {
  const EntranceBand({super.key, required this.words});

  final EntranceFailure words;

  @override
  Widget build(BuildContext context) {
    final (:title, :body) = words;
    return Arrive(
      turn: 0,
      afterShapes: false,
      child: Semantics(
        liveRegion: true,
        child: StatusBanner(
          tone: StatusBannerTone.failed,
          sign: Sign.info,
          title: body == null ? null : title,
          text: body ?? title,
          margin: EdgeInsets.zero,
        ),
      ),
    );
  }
}
