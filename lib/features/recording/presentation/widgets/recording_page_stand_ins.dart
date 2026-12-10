import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/still_rows.dart';
import '../../../../shared/widgets/wide_page_sides.dart';

class RecordingStillPage extends StatelessWidget {
  const RecordingStillPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return _Page(
      onBack: onBack,
      trailing: const ExcludeSemantics(
        child: AppDisc(
          enabled: false,
          child: BrushSign(Sign.dots, turns: 0.25),
        ),
      ),
      child: Semantics(
        image: true,
        label: AppLocalizations.of(context).common_loading,
        excludeSemantics: true,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 18,
          children: [
            FractionallySizedBox(widthFactor: .7, child: ClayBar(height: 24)),
            FractionallySizedBox(widthFactor: .5, child: ClayBar()),
            ClayBar(height: 64),
            StillRows(),
          ],
        ),
      ),
    );
  }
}

class RecordingGone extends StatelessWidget {
  const RecordingGone({
    super.key,
    required this.onBack,
    required this.onSeeRecordings,
  });

  final VoidCallback onBack;
  final VoidCallback onSeeRecordings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Page(
      onBack: onBack,
      child: _Message(
        sentence: l10n.recording_gone,
        action: AppButton(
          label: l10n.recording_seeRecordings,
          tone: HandCutButtonTone.quietOnCard,
          size: HandCutButtonSize.small,
          onPressed: onSeeRecordings,
        ),
      ),
    );
  }
}

class RecordingNotLoaded extends StatelessWidget {
  const RecordingNotLoaded({
    super.key,
    required this.onBack,
    required this.onRetry,
  });

  final VoidCallback onBack;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Page(
      onBack: onBack,
      child: _Message(
        sentence: l10n.recording_loadFailed,
        action: AppButton(
          label: l10n.common_retry,
          sign: Sign.again,
          tone: HandCutButtonTone.quietOnCard,
          size: HandCutButtonSize.small,
          onPressed: onRetry,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.sentence, required this.action});

  final String sentence;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: SpacingScale.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          const Center(
            child: AppDisc(
              size: DiscSize.sign,
              tone: DiscTone.onCard,
              child: BrushSign(Sign.layers),
            ),
          ),
          Text(
            sentence,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 17,
              color: AppColors.of(context).foreground,
            ),
          ),
          Center(child: action),
        ],
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.onBack, required this.child, this.trailing});

  final VoidCallback onBack;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: WidePageSides(
          start: SpacingScale.s16,
          end: SpacingScale.s16,
          builder: (context, start, end) => SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              start,
              6,
              end,
              SpacingScale.s24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                SizedBox(
                  height: SpacingScale.s48,
                  child: Row(
                    children: [
                      RoundButton.sign(
                        sign: Sign.back,
                        semanticLabel: AppLocalizations.of(context).common_back,
                        onPressed: onBack,
                        size: RoundButtonSize.small,
                        tone: RoundButtonTone.resting,
                      ),
                      const Spacer(),
                      ?trailing,
                    ],
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
