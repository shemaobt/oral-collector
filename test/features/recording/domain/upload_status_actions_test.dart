/// Which upload statuses the two retry affordances answer to.
///
/// Both used to treat `uploading` as a failure: Retry would fire a second
/// upload over the live one, and the list's bulk action would appear — and
/// then delete — while the recording was still on its way up (ENG-46).
///
/// The bulk action is no longer destructive (ENG-404) and no longer matches
/// `failed` alone. `failed_exhausted` is the status that most needs it: it left
/// the queue for good and will not be attempted again without one. The three
/// failures a bare retry cannot fix — a duplicate title, a short description, a
/// missing audio file — stay out, because each would fail the same way again
/// and each already has its own banner routing the user to the actual fix.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/upload_status_actions.dart';

void main() {
  group('canRetryUpload', () {
    const cases = <({String status, int retryCount, bool expected})>[
      (status: 'uploading', retryCount: 0, expected: false),
      (status: 'failed', retryCount: 0, expected: true),
      (status: 'failed_exhausted', retryCount: 5, expected: true),
      (status: 'failed_refused', retryCount: 5, expected: true),
      (status: 'failed_refused_size_mismatch', retryCount: 5, expected: true),
      (status: 'local', retryCount: 0, expected: false),
      (status: 'local', retryCount: 1, expected: true),
      (status: 'uploaded', retryCount: 0, expected: false),
    ];

    for (final c in cases) {
      test('${c.status} at retryCount ${c.retryCount} -> ${c.expected}', () {
        expect(canRetryUpload(c.status, c.retryCount), c.expected);
      });
    }
  });
}
