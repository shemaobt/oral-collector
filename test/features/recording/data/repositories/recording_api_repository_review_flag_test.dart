/// The pendency filter has to survive the trip to the query string (ENG-381).
///
/// Every layer above this one can be green while the parameter never reaches
/// the server under the name it expects: `review_flag` takes one code out of a
/// closed set and answers 422 to anything else, so a typo in the key or the
/// value is a production failure with the whole suite passing.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_api_repository_impl.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late Uri requested;
  late String answer;
  late RecordingApiRepositoryImpl repo;

  setUp(() {
    answer = '[]';
    final storage = _MockSecureStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
    final httpClient = MockClient((request) async {
      requested = request.url;
      return http.Response(answer, 200);
    });
    repo = RecordingApiRepositoryImpl(
      client: AuthenticatedClient(client: httpClient, storage: storage),
      reporter: const NoopErrorReporter(),
    );
  });

  test('omits the review flag parameter when no pendency is chosen', () async {
    await repo.listRecordings('p-1');

    expect(requested.queryParameters.containsKey('review_flag'), isFalse);
  });

  test('asks for every recording missing a detail in one query', () async {
    await repo.listRecordings('p-1', anyReviewFlag: true);

    expect(requested.queryParameters['any_review_flag'], 'true');
  });

  test('reads how many recordings of the project miss a detail', () async {
    answer = '{"count": 9}';

    final count = await repo.countRecordings('p-1', anyReviewFlag: true);

    expect(count, 9);
    expect(requested.path, '/api/oc/recordings/count');
    expect(requested.queryParameters, {
      'project_id': 'p-1',
      'any_review_flag': 'true',
    });
  });
}
