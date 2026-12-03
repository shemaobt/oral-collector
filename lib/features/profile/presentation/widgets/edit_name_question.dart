import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/app_question.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart';

Future<String?> askName(BuildContext context, {required String current}) {
  final l10n = AppLocalizations.of(context);
  var name = current;
  return showAppQuestion<String>(
    context: context,
    title: l10n.profile_editName,
    body: _NameField(current: current, onChanged: (value) => name = value),
    actionsBuilder: (ctx) => [
      AppButton(
        label: l10n.common_cancel,
        tone: HandCutButtonTone.quiet,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(),
      ),
      AppButton(
        label: l10n.common_save,
        size: HandCutButtonSize.small,
        onPressed: () => Navigator.of(ctx).pop(name.trim()),
      ),
    ],
  );
}

class _NameField extends ConsumerStatefulWidget {
  const _NameField({required this.current, required this.onChanged});

  final String current;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends ConsumerState<_NameField> {
  late final _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final field = AppField(
      controller: _controller,
      hint: l10n.profile_nameHint,
      autofocus: true,
      onCard: true,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onChanged: widget.onChanged,
      onFieldSubmitted: (value) => Navigator.of(context).pop(value.trim()),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ref.watch(isWebPlatformProvider)
          ? AppLabelled(label: l10n.auth_nameLabel, child: field)
          : field,
    );
  }
}
