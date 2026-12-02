import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/content_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/genre_helpers.dart';
import '../../../../shared/widgets/big_choice.dart';
import '../../../genre/domain/entities/genre.dart';
import '../../../genre/presentation/notifiers/genre_notifier.dart';
import '../../domain/entities/classification.dart';
import 'save_recording_notifier.dart';
import 'save_step_frame.dart';

class GenreStep extends ConsumerWidget {
  const GenreStep({
    super.key,
    required this.target,
    required this.recording,
    required this.onChosen,
    required this.later,
  });

  final SaveRecordingTarget target;
  final Widget recording;
  final ValueChanged<Genre> onChosen;
  final Widget later;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final genres = ref.watch(genreNotifierProvider.select((s) => s.genres));
    final (chosen, busy) = ref.watch(
      saveRecordingProvider(target).select((s) => (s.genreId, s.classifying)),
    );
    return SaveStepFrame(
      step: 3,
      recording: recording,
      title: l10n.saveForm_whatGenre,
      later: later,
      body: BigChoiceRow(
        choices: [
          for (final genre in genres)
            if (recordingHasGenre(genre.id))
              BigChoice.genre(
                label: localizedGenreName(l10n, genre.name, id: genre.id),
                sign: genreSign(genre.icon),
                chosen: genre.id == chosen,
                onTap: busy ? null : () => onChosen(genre),
              ),
        ],
      ),
    );
  }
}
