import '../../domain/entities/local_recording_entity.dart';
import '../../domain/entities/recording_filter.dart';
import '../../domain/entities/review_pendency.dart';
import '../../domain/recording_row_state.dart';
import '../../domain/upload_refusal.dart';

enum RecordingsView { all, missing, waiting }

bool _isWaiting(LocalRecordingEntity r) =>
    willSendStatuses.contains(r.uploadStatus);

bool _neverSentAndMissing(LocalRecordingEntity r) =>
    (r.serverId ?? '').isEmpty && recordingPendencies(r).isNotEmpty;

bool _needsYou(LocalRecordingEntity r) =>
    recordingRowState(r, recordingActive: false) == RecordingRowState.needsYou;

class RecordingsListState {
  final List<LocalRecordingEntity> recordings;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;

  /// Whether the last attempt to reach the server ended in an error.
  ///
  /// Kept apart from an empty [recordings] because the two mean opposite
  /// things to the reader: "there is nothing here" is an answer about the
  /// project, and a 5xx, a timeout or an expired session is not an answer at
  /// all. Under a server-side filter the difference is the whole message — an
  /// empty list would otherwise say the work is done.
  final bool fetchFailed;
  final String? selectedGenreId;
  final String? selectedSubcategoryId;
  final String? selectedStorytellerId;
  final String? selectedUserId;
  final bool onlyNeedsCleaning;

  final String searchQuery;
  final String searchAnswered;
  final Set<String> leaving;
  final RecordingsView view;
  final int? missingOnServer;
  final int? allOnServer;
  final List<LocalRecordingEntity> device;
  final List<LocalRecordingEntity>? unnarrowed;
  final int? previewCount;
  final bool searchPending;

  const RecordingsListState({
    this.recordings = const [],
    this.isLoading = true,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.fetchFailed = false,
    this.selectedGenreId,
    this.selectedSubcategoryId,
    this.selectedStorytellerId,
    this.selectedUserId,
    this.onlyNeedsCleaning = false,
    this.searchQuery = '',
    this.searchAnswered = '',
    this.leaving = const {},
    this.view = RecordingsView.all,
    this.missingOnServer,
    this.allOnServer,
    this.device = const [],
    this.unnarrowed,
    this.previewCount,
    this.searchPending = false,
  });

  RecordingsListState copyWith({
    List<LocalRecordingEntity>? recordings,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    bool? fetchFailed,
    String? selectedGenreId,
    String? selectedSubcategoryId,
    String? selectedStorytellerId,
    String? selectedUserId,
    bool? onlyNeedsCleaning,
    String? searchQuery,
    String? searchAnswered,
    Set<String>? leaving,
    RecordingsView? view,
    int? missingOnServer,
    bool clearMissingOnServer = false,
    int? allOnServer,
    bool clearAllOnServer = false,
    List<LocalRecordingEntity>? device,
    List<LocalRecordingEntity>? unnarrowed,
    bool clearUnnarrowed = false,
    int? previewCount,
    bool clearPreviewCount = false,
    bool clearGenreId = false,
    bool clearSubcategoryId = false,
    bool clearStorytellerId = false,
    bool clearUserId = false,
    bool? searchPending,
  }) {
    return RecordingsListState(
      recordings: recordings ?? this.recordings,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      fetchFailed: fetchFailed ?? this.fetchFailed,
      selectedGenreId: clearGenreId
          ? null
          : (selectedGenreId ?? this.selectedGenreId),
      selectedSubcategoryId: clearSubcategoryId
          ? null
          : (selectedSubcategoryId ?? this.selectedSubcategoryId),
      selectedStorytellerId: clearStorytellerId
          ? null
          : (selectedStorytellerId ?? this.selectedStorytellerId),
      selectedUserId: clearUserId
          ? null
          : (selectedUserId ?? this.selectedUserId),
      onlyNeedsCleaning: onlyNeedsCleaning ?? this.onlyNeedsCleaning,
      searchQuery: searchQuery ?? this.searchQuery,
      searchAnswered: searchAnswered ?? this.searchAnswered,
      leaving: leaving ?? this.leaving,
      view: view ?? this.view,
      missingOnServer: clearMissingOnServer
          ? null
          : (missingOnServer ?? this.missingOnServer),
      allOnServer: clearAllOnServer ? null : (allOnServer ?? this.allOnServer),
      device: device ?? this.device,
      unnarrowed: clearUnnarrowed ? null : (unnarrowed ?? this.unnarrowed),
      previewCount: clearPreviewCount
          ? null
          : (previewCount ?? this.previewCount),
      searchPending: searchPending ?? this.searchPending,
    );
  }

  int get activeFilterCount {
    var count = 0;
    if (selectedGenreId != null) count++;
    if (selectedSubcategoryId != null) count++;
    if (selectedStorytellerId != null) count++;
    if (selectedUserId != null) count++;
    if (onlyNeedsCleaning) count++;
    return count;
  }

  RecordingsListState withFilter(RecordingFilter filter) => copyWith(
    selectedGenreId: filter.genreId,
    clearGenreId: filter.genreId == null,
    selectedSubcategoryId: filter.subcategoryId,
    clearSubcategoryId: filter.subcategoryId == null,
    selectedStorytellerId: filter.storytellerId,
    clearStorytellerId: filter.storytellerId == null,
    selectedUserId: filter.userId,
    clearUserId: filter.userId == null,
    onlyNeedsCleaning: filter.onlyNeedsCleaning,
  );

  RecordingFilter get filter => (
    genreId: selectedGenreId,
    subcategoryId: selectedSubcategoryId,
    storytellerId: selectedStorytellerId,
    userId: selectedUserId,
    onlyNeedsCleaning: onlyNeedsCleaning,
  );

  bool isLeaving(LocalRecordingEntity recording) =>
      leaving.contains(recording.id) || leaving.contains(recording.serverId);

  Iterable<LocalRecordingEntity> get _present =>
      device.where((r) => !isLeaving(r));

  int? get missingCount => switch (missingOnServer) {
    null => null,
    final onServer => onServer + _present.where(_neverSentAndMissing).length,
  };

  int? get viewTotal => switch (view) {
    RecordingsView.all => switch (allOnServer) {
      null => null,
      final onServer =>
        onServer + _present.where((r) => (r.serverId ?? '').isEmpty).length,
    },
    RecordingsView.missing => missingCount,
    RecordingsView.waiting => waitingCount,
  };

  int get waitingCount => _present.where(_isWaiting).length;

  bool _inView(LocalRecordingEntity r) => switch (view) {
    RecordingsView.all => true,
    RecordingsView.missing =>
      r.serverUploadStatus != null || _neverSentAndMissing(r),
    RecordingsView.waiting => _isWaiting(r),
  };

  List<LocalRecordingEntity> get _source =>
      view == RecordingsView.waiting ? device : recordings;

  bool get projectIsEmpty => !fetchFailed && recordings.isEmpty && !narrowed;

  bool get narrowed =>
      activeFilterCount > 0 ||
      searchQuery.isNotEmpty ||
      view != RecordingsView.all;

  bool get viewIsEmpty => !_source.any(_inView);

  bool get loading =>
      (isLoading || searchPending) && view != RecordingsView.waiting;

  bool get checking => isRefreshing && view != RecordingsView.waiting;

  bool _inBlock(LocalRecordingEntity r) =>
      view == RecordingsView.all && _needsYou(r) && !isLeaving(r);

  List<LocalRecordingEntity> get needsYou =>
      filteredRecordings.where(_inBlock).toList();

  List<LocalRecordingEntity> get listed =>
      filteredRecordings.where((r) => !_inBlock(r)).toList();

  List<LocalRecordingEntity> get shownRecordings =>
      filteredRecordings.where((r) => !isLeaving(r)).toList();

  List<LocalRecordingEntity> get filteredRecordings {
    var list = _source.where(_inView).toList();

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      final served = searchAnswered == searchQuery;
      list = list.where((r) {
        if (served && r.serverUploadStatus != null) return true;
        final title = (r.title ?? '').toLowerCase();
        final desc = (r.description ?? '').toLowerCase();
        return title.contains(q) || desc.contains(q);
      }).toList();
    }

    if (selectedGenreId != null) {
      list = list.where((r) => r.genreId == selectedGenreId).toList();
    }

    if (selectedSubcategoryId != null) {
      list = list
          .where((r) => r.subcategoryId == selectedSubcategoryId)
          .toList();
    }

    if (selectedStorytellerId != null) {
      list = list
          .where((r) => r.storytellerId == selectedStorytellerId)
          .toList();
    }

    if (selectedUserId != null) {
      list = list.where((r) => r.userId == selectedUserId).toList();
    }

    if (onlyNeedsCleaning) {
      list = list.where((r) => r.cleaningStatus == 'needs_cleaning').toList();
    }

    return list;
  }
}
