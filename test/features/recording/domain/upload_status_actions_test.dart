/// Which upload statuses a bare retry answers to.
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
  group('isRetryableFailure', () {
    const cases = <({String status, bool expected})>[
      (status: 'uploading', expected: false),
      (status: 'failed', expected: true),
      (status: 'failed_exhausted', expected: true),
      (status: 'failed_refused', expected: true),
      (status: 'failed_refused_size_mismatch', expected: true),
      (status: 'local', expected: false),
      (status: 'uploaded', expected: false),
    ];

    for (final c in cases) {
      test('${c.status} -> ${c.expected}', () {
        expect(isRetryableFailure(c.status), c.expected);
      });
    }
  });
}
