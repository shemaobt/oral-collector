import '../../../../core/serialization/safe_read.dart';

enum SplitState { running, done, failed, notStarted }

class SplitStatus {
  const SplitStatus({required this.state, this.partIds = const []});

  factory SplitStatus.fromJson(Map<String, dynamic> json) => SplitStatus(
    state: switch (readString(json, 'splitting_status')) {
      'completed' || 'archived_after_split' => SplitState.done,
      'failed' => SplitState.failed,
      'none' => SplitState.notStarted,
      _ => SplitState.running,
    },
    partIds: [
      ...(json['segment_ids'] as List<dynamic>? ?? const [])
          .whereType<String>(),
    ],
  );

  final SplitState state;
  final List<String> partIds;
}
