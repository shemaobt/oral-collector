import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_field.dart';
import '../../../../shared/widgets/app_labelled.dart';
import '../../../../shared/widgets/brush_sign.dart';
import 'save_recording_notifier.dart';

const double _fieldHeight = 52;
const double _fieldIcon = 48;

class WebTitleField extends ConsumerStatefulWidget {
  const WebTitleField({
    super.key,
    required this.target,
    required this.datedTitle,
  });

  final SaveRecordingTarget target;
  final String datedTitle;

  @override
  ConsumerState<WebTitleField> createState() => _WebTitleFieldState();
}

class _WebTitleFieldState extends ConsumerState<WebTitleField> {
  late final _text = TextEditingController(
    text: ref.read(saveRecordingProvider(widget.target)).title,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = saveRecordingProvider(widget.target);
    ref.listen(provider.select((s) => s.title), (_, title) {
      if (title != _text.text) _text.text = title;
    });
    return AppLabelled(
      label: AppLocalizations.of(context).saveForm_titleOptional,
      gap: SpacingScale.s12,
      child: AppField(
        controller: _text,
        hint: widget.datedTitle,
        textCapitalization: TextCapitalization.sentences,
        suffixIcon: SizedBox(
          width: _fieldIcon,
          height: _fieldHeight,
          child: Center(
            child: BrushSign(
              Sign.pencil,
              size: 18,
              color: AppColors.of(context).secondary,
            ),
          ),
        ),
        onChanged: ref.read(provider.notifier).retitle,
      ),
    );
  }
}
