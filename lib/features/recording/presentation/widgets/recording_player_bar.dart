import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_tile.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/clay_bar.dart';
import '../../../screen_tips/presentation/screen_tip_for.dart';
import '../../../screen_tips/presentation/seen_tips_notifier.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/recording_player_notifier.dart';
import '../notifiers/recording_player_state.dart';
import '../notifiers/recording_session_notifier.dart';
import 'recording_player_controls.dart';

class RecordingPlayerBar extends ConsumerWidget {
  const RecordingPlayerBar({super.key, required this.recording});

  final LocalRecordingEntity recording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordingPlayerProvider(recording.id));

    final filePath = kIsWeb ? null : recording.localFilePath;
    final url = recording.gcsUrl;
    Future.microtask(() {
      ref
          .read(recordingPlayerProvider(recording.id).notifier)
          .load(filePath: filePath, url: url);
    });

    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);

    if (state.isLoading) {
      return _Stand(
        child: Semantics(
          image: true,
          label: l10n.common_loading,
          child: const ClayBar(),
        ),
      );
    }

    final message = switch (state.errorKind) {
      RecordingPlayerError.fileNotFound => l10n.recording_audioFileNotFound,
      RecordingPlayerError.loadFailed => l10n.recording_audioLoadFailed,
      null => state.hasAudio ? null : l10n.recording_noAudioAvailable,
    };
    if (message != null) {
      return _Stand(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: state.errorKind == null ? colors.secondary : colors.error,
          ),
        ),
      );
    }

    final controls = ScreenTipFor(
      tip: TipPlace.recording,
      sign: Sign.play,
      title: l10n.tips_recordingTitle,
      message: l10n.tips_recordingMessage,
      child: RecordingPlayerControls(recordingId: recording.id),
    );
    final spaceKeyWorks =
        ref.watch(isWebPlatformProvider) &&
        MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    if (!spaceKeyWorks) return controls;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        controls,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.recording_spaceKeyHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: colors.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stand extends StatelessWidget {
  const _Stand({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: SpacingScale.s16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 64,
          minWidth: double.infinity,
        ),
        child: Center(heightFactor: 1, child: child),
      ),
    );
  }
}
