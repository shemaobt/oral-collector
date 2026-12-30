/// Why the upload queue declined to run. Offline is not one of these: the app
/// already shows an offline banner everywhere it matters. The Wi-Fi-only policy
/// had no such signal, so a tap on "sync pending" over cellular looked like a
/// dead button (ENG-355).
enum SyncBlockReason { wifiOnly }

class SyncState {
  final bool isOnline;
  final bool connectivityKnown;
  final int pendingCount;
  final int pendingUploadCount;
  final int stoppedCount;
  final int webSendingCount;
  final String? uploadingId;
  final int syncProgress;
  final DateTime? lastSyncAt;
  final DateTime? lastSentAt;
  final bool autoUploadWifiOnly;
  final bool autoRemoveAfterUpload;
  final int totalQueueSizeBytes;
  final int totalUploadedBytes;
  final String? currentFileName;
  final double uploadSpeedBps;
  final SyncBlockReason? blockReason;

  const SyncState({
    this.isOnline = false,
    this.connectivityKnown = false,
    this.pendingCount = 0,
    this.pendingUploadCount = 0,
    this.stoppedCount = 0,
    this.webSendingCount = 0,
    this.uploadingId,
    this.syncProgress = 0,
    this.lastSyncAt,
    this.lastSentAt,
    this.autoUploadWifiOnly = true,
    this.autoRemoveAfterUpload = true,
    this.totalQueueSizeBytes = 0,
    this.totalUploadedBytes = 0,
    this.currentFileName,
    this.uploadSpeedBps = 0,
    this.blockReason,
  });

  Duration? get estimatedTimeRemaining {
    if (uploadSpeedBps <= 0) return null;
    final remaining = totalQueueSizeBytes - totalUploadedBytes;
    if (remaining <= 0) return null;
    return Duration(seconds: (remaining / uploadSpeedBps).ceil());
  }

  SyncState copyWith({
    bool? isOnline,
    bool? connectivityKnown,
    int? pendingCount,
    int? pendingUploadCount,
    int? stoppedCount,
    int? webSendingCount,
    String? uploadingId,
    int? syncProgress,
    DateTime? lastSyncAt,
    DateTime? lastSentAt,
    bool? autoUploadWifiOnly,
    bool? autoRemoveAfterUpload,
    int? totalQueueSizeBytes,
    int? totalUploadedBytes,
    String? currentFileName,
    double? uploadSpeedBps,
    SyncBlockReason? blockReason,
    bool clearUploadingId = false,
    bool clearLastSyncAt = false,
    bool clearCurrentFileName = false,
    bool clearBlockReason = false,
  }) {
    return SyncState(
      isOnline: isOnline ?? this.isOnline,
      connectivityKnown: connectivityKnown ?? this.connectivityKnown,
      pendingCount: pendingCount ?? this.pendingCount,
      pendingUploadCount: pendingUploadCount ?? this.pendingUploadCount,
      stoppedCount: stoppedCount ?? this.stoppedCount,
      webSendingCount: webSendingCount ?? this.webSendingCount,
      uploadingId: clearUploadingId ? null : (uploadingId ?? this.uploadingId),
      syncProgress: syncProgress ?? this.syncProgress,
      lastSyncAt: clearLastSyncAt ? null : (lastSyncAt ?? this.lastSyncAt),
      lastSentAt: lastSentAt ?? this.lastSentAt,
      autoUploadWifiOnly: autoUploadWifiOnly ?? this.autoUploadWifiOnly,
      autoRemoveAfterUpload:
          autoRemoveAfterUpload ?? this.autoRemoveAfterUpload,
      totalQueueSizeBytes: totalQueueSizeBytes ?? this.totalQueueSizeBytes,
      totalUploadedBytes: totalUploadedBytes ?? this.totalUploadedBytes,
      currentFileName: clearCurrentFileName
          ? null
          : (currentFileName ?? this.currentFileName),
      uploadSpeedBps: uploadSpeedBps ?? this.uploadSpeedBps,
      blockReason: clearBlockReason ? null : (blockReason ?? this.blockReason),
    );
  }
}

class SyncSettings {
  final bool autoUploadWifiOnly;
  final bool autoRemoveAfterUpload;

  const SyncSettings({
    required this.autoUploadWifiOnly,
    required this.autoRemoveAfterUpload,
  });
}
