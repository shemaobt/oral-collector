import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/split_status.dart';

void main() {
  for (final (wire, state) in [
    ('splitting', SplitState.running),
    ('completed', SplitState.done),
    ('archived_after_split', SplitState.done),
    ('failed', SplitState.failed),
    ('none', SplitState.notStarted),
    ('a status this build never heard of', SplitState.running),
  ]) {
    test('«$wire» reads as ${state.name}', () {
      final status = SplitStatus.fromJson({
        'recording_id': 'r-1',
        'splitting_status': wire,
      });

      expect(status.state, state);
    });
  }

  test('the parts come in the order the server lists them', () {
    final status = SplitStatus.fromJson({
      'recording_id': 'r-1',
      'splitting_status': 'completed',
      'segment_ids': ['p-1', 'p-2', 'p-3'],
    });

    expect(status.partIds, ['p-1', 'p-2', 'p-3']);
  });
}
