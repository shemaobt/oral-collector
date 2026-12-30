import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../../shared/widgets/quick_notice.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';
import '../../../recording/presentation/widgets/finish_recording_first.dart';

const double _fieldTopOnPhone = 6;
const double _fieldTopOnWeb = 14;

final _askingProvider = StateProvider<bool>((_) => false);

Future<void> deleteAccount(BuildContext context, WidgetRef ref) async {
  if (refusedWhileRecording(context, ref)) return;
  final asking = ref.read(_askingProvider.notifier);
  if (asking.state) return;
  asking.state = true;
  try {
    if (!await _asked(context, ref) || !context.mounted) return;
  } finally {
    asking.state = false;
  }
  final router = GoRouter.of(context);
  final notice = quickNoticeOf(context);
  final failed = AppLocalizations.of(context).profile_deleteAccountFailed;
  if (await ref.read(authNotifierProvider.notifier).deleteAccount()) {
    router.go('/login');
  } else {
    notice.show(failed, tone: QuickNoticeTone.failed);
  }
}

Future<bool> _asked(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final onWeb = ref.read(isWebPlatformProvider);
  final userId = ref.read(authNotifierProvider).currentUser?.id;
  final rows = ref.read(localRecordingRepositoryProvider);
  final unsent = userId == null
      ? 0
      : await rows.countUnsentOf(userId) +
            (onWeb ? await rows.countWebUploadingOf(userId) : 0);
  if (!context.mounted) return false;
  final warning = [
    l10n.profile_deleteAccountWarning,
    if (unsent > 0) l10n.profile_deleteAccountUnsent(unsent),
  ].join('\n\n');
  if (!onWeb) {
    final goOn = await _ask(
      context,
      message: warning,
      yes: (pop) => AppButton(
        label: l10n.common_continue,
        size: HandCutButtonSize.small,
        onPressed: pop,
      ),
    );
    if (!goOn || !context.mounted) return false;
  }
  final word = l10n.profile_typeDeleteWord;
  final matches = ValueNotifier(false);
  final deleted = await _ask(
    context,
    body: _WordField(
      word: word,
      warning: onWeb ? warning : null,
      onChanged: (typed) =>
          matches.value = typed.trim().toUpperCase() == word.toUpperCase(),
    ),
    yes: (pop) => ValueListenableBuilder(
      valueListenable: matches,
      builder: (_, on, _) => AppButton(
        label: l10n.profile_deleteAccount,
        tone: HandCutButtonTone.danger,
        size: HandCutButtonSize.small,
        onPressed: on ? pop : null,
      ),
    ),
  );
  matches.dispose();
  return deleted;
}

Future<bool> _ask(
  BuildContext context, {
  String? message,
  Widget? body,
  required Widget Function(VoidCallback pop) yes,
}) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showAppQuestion<bool>(
    context: context,
    title: l10n.profile_deleteAccountTitle,
    message: message,
    body: body,
    actionsBuilder: (ctx) => [
      AppButton(
        label: l10n.common_cancel,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(false),
      ),
      yes(() => Navigator.of(ctx).pop(true)),
    ],
  );
  return answer ?? false;
}

class _WordField extends StatelessWidget {
  const _WordField({
    required this.word,
    required this.warning,
    required this.onChanged,
  });

  final String word;
  final String? warning;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final warning = this.warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warning != null)
          Text(
            warning,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.45,
              color: AppColors.of(context).secondary,
            ),
          ),
        SizedBox(height: warning == null ? _fieldTopOnPhone : _fieldTopOnWeb),
        AppLabelled(
          label: AppLocalizations.of(context).profile_typeDelete(word),
          child: AppField(
            hint: word,
            autofocus: true,
            autocorrect: false,
            onCard: true,
            textCapitalization: TextCapitalization.characters,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
