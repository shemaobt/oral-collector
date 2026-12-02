import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/platform/file_ops.dart' as file_ops;
import '../../../../shared/utils/recording_description.dart';
import '../../../../shared/utils/recording_title.dart';
import '../../../project/presentation/notifiers/project_notifier.dart';
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/services/confirmation_draft_store.dart';
import '../../domain/entities/classification.dart';
import '../../domain/entities/local_recording_entity.dart';
import '../notifiers/interrupted_sessions_notifier.dart';
import '../notifiers/recording_session_state.dart';

typedef SaveRecordingTarget = RecordingResult;

class SaveRecordingState {
  const SaveRecordingState({this.storytellerId, this.description = ''});

  final String? storytellerId;
  final String description;

  bool get canSave =>
      storytellerId != null && isDescriptionSufficient(description);
}

final saveRecordingProvider = NotifierProvider.autoDispose
    .family<SaveRecordingNotifier, SaveRecordingState, SaveRecordingTarget>(
      SaveRecordingNotifier.new,
    );

class SaveRecordingNotifier
    extends AutoDisposeFamilyNotifier<SaveRecordingState, SaveRecordingTarget> {
  static const _drafts = ConfirmationDraftStore();

  bool _busy = false;
  bool _touched = false;
  String? _owner;

  @override
  SaveRecordingState build(SaveRecordingTarget arg) {
    _owner = ref.read(authNotifierProvider).currentUser?.id;
    unawaited(_restore());
    return const SaveRecordingState();
  }

  Future<void> _restore() async {
    final owner = _owner;
    if (owner == null) return;
    final draft = await _drafts.read(owner, arg.filePath);
    if (draft == null || _touched) return;
    state = SaveRecordingState(
      storytellerId: draft.storytellerId,
      description: draft.description,
    );
  }

  void choose(String storytellerId) => _change(
    SaveRecordingState(
      storytellerId: storytellerId,
      description: state.description,
    ),
  );

  void describe(String text) => _change(
    SaveRecordingState(storytellerId: state.storytellerId, description: text),
  );

  void _change(SaveRecordingState next) {
    _touched = true;
    state = next;
    final owner = _owner;
    if (owner == null) return;
    unawaited(
      _drafts.write(
        owner,
        arg.filePath,
        ConfirmationDraft(
          title: '',
          description: next.description,
          storytellerId: next.storytellerId,
        ),
      ),
    );
  }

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
    final interrupted = ref.read(interruptedSessionsNotifierProvider.notifier);
    final projectId = ref.read(projectNotifierProvider).activeProject?.id ?? '';
    final repo = ref.read(localRecordingRepositoryProvider);
    final sync = ref.read(syncNotifierProvider.notifier);
    final userId = ref.read(authNotifierProvider).currentUser?.id;
    final sessionId = result.sessionId;
    final (:title, :startedAt, :kept) = await recording(locale);
    final savedAt = DateTime.now();

    await repo.saveRecording(
      LocalRecordingEntity(
        id: '${savedAt.millisecondsSinceEpoch}_${kUnclassifiedGenreId.hashCode}',
        projectId: projectId,
        genreId: kUnclassifiedGenreId,
        subcategoryId: kUnclassifiedSubcategoryId,
        storytellerId: state.storytellerId,
        userId: userId,
        title: title,
        automaticTitle: defaultRecordingTitle(locale: locale, now: startedAt),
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
    if (kept && sessionId != null) {
      await interrupted.confirmRecovery(
        sessionId,
        keepPath: result.filePath,
        durationSeconds: result.durationSeconds,
      );
    }
    final owner = _owner;
    if (owner != null) await _drafts.clear(owner, result.filePath);
    unawaited(sync.processQueue());
  }

  Future<({String title, DateTime? startedAt, bool kept})> recording(
    String locale,
  ) async {
    final projectId = ref.read(projectNotifierProvider).activeProject?.id ?? '';
    final recordings = ref.read(localRecordingRepositoryProvider);
    final sessions = ref.read(recordingSessionRepositoryProvider);
    final sessionId = arg.sessionId;
    final session = sessionId == null
        ? null
        : await sessions.getById(sessionId);
    final existing = await recordings.getAllRecordings(projectId);
    final startedAt = session?.startedAt ?? DateTime.now();
    return (
      title: defaultRecordingTitle(
        locale: locale,
        now: startedAt,
        existing: existing.map((r) => r.title),
      ),
      startedAt: startedAt,
      kept: session?.status == 'crashed',
    );
  }
}
