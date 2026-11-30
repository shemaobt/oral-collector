import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../storyteller/domain/entities/storyteller.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/recording_session_state.dart';

class SaveRecordingState {
  const SaveRecordingState({this.storyteller, this.description = ''});

  final Storyteller? storyteller;
  final String description;

  bool get canSave =>
      storyteller != null && isDescriptionSufficient(description);
}

final saveRecordingProvider = NotifierProvider.autoDispose
    .family<SaveRecordingNotifier, SaveRecordingState, RecordingResult>(
      SaveRecordingNotifier.new,
    );

class SaveRecordingNotifier
    extends AutoDisposeFamilyNotifier<SaveRecordingState, RecordingResult> {
  @override
  SaveRecordingState build(RecordingResult arg) => const SaveRecordingState();

  bool _busy = false;

  void choose(Storyteller storyteller) => state = SaveRecordingState(
    storyteller: storyteller,
    description: state.description,
  );

  void describe(String text) => state = SaveRecordingState(
    storyteller: state.storyteller,
    description: text,
  );

  Future<void> save({required String locale}) async {
    if (_busy || !state.canSave) return;
    _busy = true;
    try {
      await _write(locale);
    } catch (_) {
      _busy = false;
      rethrow;
    }
  }

  Future<void> _write(String locale) async {
    final result = arg;
    final projectId = ref.read(projectNotifierProvider).activeProject?.id ?? '';
    final repo = ref.read(localRecordingRepositoryProvider);
    final sync = ref.read(syncNotifierProvider.notifier);
    final userId = ref.read(authNotifierProvider).currentUser?.id;
    final sessionId = result.sessionId;
    final session = sessionId == null
        ? null
        : await ref.read(recordingSessionRepositoryProvider).getById(sessionId);
    final title = defaultRecordingTitle(
      locale: locale,
      now: session?.startedAt,
      existing: (await repo.getAllRecordings(projectId)).map((r) => r.title),
    );
    final savedAt = DateTime.now();

    await repo.saveRecording(
      LocalRecordingEntity(
        id: '${savedAt.millisecondsSinceEpoch}_${kUnclassifiedGenreId.hashCode}',
        projectId: projectId,
        genreId: kUnclassifiedGenreId,
        subcategoryId: kUnclassifiedSubcategoryId,
        storytellerId: state.storyteller!.id,
        userId: userId,
        title: title,
        description: state.description.trim(),
        durationSeconds: result.durationSeconds,
        fileSizeBytes: await file_ops.fileLength(result.filePath),
        format: result.format,
        localFilePath: result.filePath,
        recordedAt: savedAt,
        uploadStatus: 'local',
        cleaningStatus: 'none',
        createdAt: savedAt,
        retryCount: 0,
        uploadedBytes: 0,
      ),
    );
    unawaited(sync.processQueue());
  }
}
