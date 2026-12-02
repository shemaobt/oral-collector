import '../../../../core/platform/disk_space.dart' as disk_space;

enum PreStartSeverity { ok, warn, refuse }

enum DuringSeverity { ok, critical, forceStop }

class StorageCheck<S> {
  const StorageCheck({
    required this.severity,
    required this.freeBytes,
    required this.estimatedSeconds,
  });

  final S severity;
  final int freeBytes;
  final int estimatedSeconds;
}

class StorageGuard {
  StorageGuard({Future<int> Function()? freeBytes})
    : _freeBytes = freeBytes ?? disk_space.getFreeBytes;

  final Future<int> Function() _freeBytes;

  static const int kBytesPerSec = 32000;

  static const int kWarnThresholdBytes = 500 * 1024 * 1024;
  static const int kRefuseThresholdBytes = 50 * 1024 * 1024;
  static const int kCriticalThresholdBytes = 100 * 1024 * 1024;
  static const int kForceStopThresholdBytes = 20 * 1024 * 1024;

  Future<StorageCheck<PreStartSeverity>> checkBeforeStart() async {
    final free = await _freeBytes();
    final severity = free < kRefuseThresholdBytes
        ? PreStartSeverity.refuse
        : free < kWarnThresholdBytes
        ? PreStartSeverity.warn
        : PreStartSeverity.ok;
    return StorageCheck<PreStartSeverity>(
      severity: severity,
      freeBytes: free,
      estimatedSeconds: _estimateSeconds(free),
    );
  }

  Future<StorageCheck<DuringSeverity>> checkDuring() async {
    final free = await _freeBytes();
    final severity = free < kForceStopThresholdBytes
        ? DuringSeverity.forceStop
        : free < kCriticalThresholdBytes
        ? DuringSeverity.critical
        : DuringSeverity.ok;
    return StorageCheck<DuringSeverity>(
      severity: severity,
      freeBytes: free,
      estimatedSeconds: _estimateSeconds(free),
    );
  }

  int _estimateSeconds(int freeBytes) {
    final usable = freeBytes - kForceStopThresholdBytes;
    return usable <= 0 ? 0 : usable ~/ kBytesPerSec;
  }
}
