import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_notifier.dart';
import '../../../../core/database/app_database.dart' show LocalStoryteller;
import '../../../../core/errors/app_exception.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../recording/data/providers.dart';
import '../../../recording/presentation/notifiers/recording_session_notifier.dart'
    show isWebPlatformProvider;
import '../../../sync/presentation/notifiers/sync_notifier.dart';
import '../../data/providers.dart';
import '../../data/repositories/local_storyteller_repository.dart';
import '../../domain/entities/storyteller.dart';
import '../../domain/repositories/storyteller_repository.dart';
import '../../domain/storyteller_fields_differing.dart';
import 'project_storytellers_state.dart';

final projectStorytellersNotifierProvider =
    NotifierProvider<ProjectStorytellersNotifier, ProjectStorytellersState>(
      ProjectStorytellersNotifier.new,
    );

class ProjectStorytellersNotifier extends Notifier<ProjectStorytellersState> {
  StorytellerRepository get _api => ref.read(storytellerApiRepositoryProvider);
  LocalStorytellerRepository get _local =>
      ref.read(localStorytellerRepositoryProvider);
  String? get _userId => ref.read(authNotifierProvider).currentUser?.id;

  // Dedupe concurrent fetch() calls for the same project — when both
  // StorytellersListScreen and StorytellerPicker are mounted, both register
  // a reconnect listener and both fire on the same connectivity flip.
  // We don't want two API hits for that. Project switches bypass.
  String? _inflightProjectId;

  final _savedOnWeb = <Storyteller>[];
  final _counts = <String, int?>{};

  @override
  ProjectStorytellersState build() {
    ref.watch(authNotifierProvider.select((s) => s.currentUser?.id));
    _counts.clear();
    return const ProjectStorytellersState();
  }

  Future<void> fetch(String projectId) async {
    if (_inflightProjectId == projectId) return;
    _inflightProjectId = projectId;
    try {
      state = state.copyWith(
        projectId: projectId,
        isLoading: true,
        clearError: true,
      );

      final cached = await _local.getByProject(projectId, _userId);
      if (state.projectId != projectId) return;
      state = state.copyWith(storytellers: _counted(cached));

      if (!ref.read(syncNotifierProvider).isOnline) {
        state = state.copyWith(isLoading: false);
        return;
      }

      try {
        final savedBefore = _savedOnWeb.length;
        final items = await _api.listByProject(projectId);
        _counts.addAll({for (final s in items) s.id: s.recordingCount});
        await _local.upsertAll(items, projectId);
        await _keepSavedSince(savedBefore, projectId);
        final merged = await _local.getByProject(projectId, _userId);
        if (state.projectId != projectId) return;
        state = state.copyWith(
          storytellers: _counted(merged),
          isLoading: false,
        );
      } on Exception catch (e, st) {
        _reportUnexpected(e, st);
        if (state.projectId != projectId) return;
        state = state.copyWith(isLoading: false, error: e);
      }
    } finally {
      _inflightProjectId = null;
    }
  }

  List<Storyteller> _counted(List<Storyteller> storytellers) => [
    for (final s in storytellers) s.copyWith(recordingCount: _counts[s.id]),
  ];

  Future<void> _keepSavedSince(int count, String projectId) async {
    for (final saved in _savedOnWeb.skip(count).toList()) {
      if (saved.projectId != projectId) continue;
      await _local.insertLocal(saved, syncStatus: 'synced');
    }
  }

  Future<Storyteller?> create({
    required String projectId,
    required String name,
    required StorytellerSex sex,
    int? age,
    String? location,
    String? dialect,
    required bool externalAcceptanceConfirmed,
    required String clientKey,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final onWeb = ref.read(isWebPlatformProvider);
      final typed = Storyteller(
        id: clientKey,
        projectId: projectId,
        name: name,
        sex: sex,
        age: age,
        location: location,
        dialect: dialect,
        externalAcceptanceConfirmed: externalAcceptanceConfirmed,
        createdAt: DateTime.now(),
        createdByUserId: _userId,
      );
      final created = onWeb ? await _sentAs(typed) : typed;
      if (onWeb) _savedOnWeb.add(created);
      await _local.insertLocal(created, syncStatus: onWeb ? 'synced' : 'local');
      final next = [
        ...state.storytellers.where((s) => s.id != created.id),
        created,
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      final shown = state.projectId == null || state.projectId == projectId;
      state = state.copyWith(
        storytellers: shown ? next : null,
        isMutating: false,
        clearError: true,
      );
      return created;
    } on Exception catch (e, st) {
      _reportUnexpected(e, st);
      state = state.copyWith(isMutating: false, error: e);
      return null;
    }
  }

  Future<Storyteller> _sentAs(Storyteller typed) async {
    final answered = await _api.create(
      projectId: typed.projectId,
      name: typed.name,
      sex: typed.sex,
      age: typed.age,
      location: typed.location,
      dialect: typed.dialect,
      externalAcceptanceConfirmed: typed.externalAcceptanceConfirmed,
      clientKey: typed.id,
    );
    final differing = storytellerFieldsDiffering(
      typed.toJson(),
      answered.toJson(),
    );
    return differing.isEmpty ? answered : _api.edit(answered.id, differing);
  }

  Future<Storyteller?> update(
    String id, {
    String? name,
    StorytellerSex? sex,
    int? age,
    bool clearAge = false,
    String? location,
    String? dialect,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final row = await _local.getRowById(id);
      final Storyteller updated;
      if (_isUnsent(row)) {
        final kept = await _local.updateUnsent(
          id,
          name: name,
          sex: sex,
          age: age,
          clearAge: clearAge,
          location: location,
          dialect: dialect,
        );
        if (!kept) {
          state = state.copyWith(
            isMutating: false,
            error: const ConflictException(),
          );
          return null;
        }
        updated = (await _local.getById(id))!;
      } else {
        final sentAs = row?.serverId;
        updated = await _api.update(
          sentAs ?? id,
          name: name,
          sex: sex,
          age: age,
          clearAge: clearAge,
          location: location,
          dialect: dialect,
        );
        await _local.insertLocal(updated, syncStatus: 'synced');
        if (sentAs != null && sentAs != id) {
          await _local.markReplaced(id);
          await ref
              .read(localRecordingRepositoryProvider)
              .reassignStorytellerId(fromId: id, toId: updated.id);
        }
      }
      final next =
          state.storytellers
              .map((s) => s.id == id || s.id == updated.id ? updated : s)
              .toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );
      state = state.copyWith(storytellers: _counted(next), isMutating: false);
      return updated;
    } on Exception catch (e, st) {
      _reportUnexpected(e, st);
      state = state.copyWith(isMutating: false, error: e);
      return null;
    }
  }

  Future<bool> delete(String id) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final row = await _local.getRowById(id);
      final renamed = row == null
          ? id.startsWith(localStorytellerIdPrefix)
          : row.syncStatus == replacedStorytellerStatus;
      final unsent = _isUnsent(row);
      if (renamed || (unsent && !await _local.deleteUnsent(id))) {
        state = state.copyWith(isMutating: false);
        return false;
      }
      if (!unsent) {
        await _api.delete(row?.serverId ?? id);
        await _local.delete(id);
      }
      await ref.read(localRecordingRepositoryProvider).clearStoryteller([
        id,
        ?row?.serverId,
      ]);
      final next = state.storytellers.where((s) => s.id != id).toList();
      state = state.copyWith(storytellers: next, isMutating: false);
      return true;
    } on Exception catch (e, st) {
      _reportUnexpected(e, st);
      state = state.copyWith(isMutating: false, error: e);
      return false;
    }
  }

  bool _isUnsent(LocalStoryteller? row) =>
      row != null && row.serverId == null && row.syncStatus != 'synced';

  void _reportUnexpected(Object error, StackTrace stackTrace) {
    // 401 é sessão expirada esperada (tratada por refresh/login alhures);
    // só erros inesperados vão à telemetria.
    if (error is UnauthorizedException) return;
    ref.read(errorReporterProvider).reportError(error, stackTrace);
  }
}
