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
  late RecordingApiRepositoryImpl repo;

  setUp(() {
    final storage = _MockSecureStorage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'test-token');
    final httpClient = MockClient((request) async {
      requested = request.url;
      final count = request.url.path.endsWith('/count');
      return http.Response(count ? '{"count": 0}' : '[]', 200);
    });
    repo = RecordingApiRepositoryImpl(
      client: AuthenticatedClient(client: httpClient, storage: storage),
      reporter: const NoopErrorReporter(),
    );
  });

  test('omits the title parameter when no title is given', () async {
    await repo.listRecordings('p-1');

    expect(requested.queryParameters.containsKey('title'), isFalse);
  });

  test('sends the title as a query parameter', () async {
    await repo.listRecordings('p-1', title: 'My Recording');

    expect(requested.queryParameters['title'], 'My Recording');
  });

  test('percent-encodes a title containing query metacharacters', () async {
    await repo.listRecordings('p-1', title: 'a&b=c d?e');

    // Round-trip through the parsed query: an unencoded '&' or '=' would split
    // into extra parameters instead of surviving as one title.
    expect(requested.queryParameters['title'], 'a&b=c d?e');
    expect(requested.queryParameters.keys, isNot(contains('b')));
  });

  test('encodes a space as %20, not +', () async {
    // Every default recording title contains a space. '+' only means space in
    // application/x-www-form-urlencoded; a query-string parser that reads the
    // URI spec literally would hand the backend a title with a '+' in it.
    await repo.listRecordings('p-1', title: 'My Recording');

    expect(requested.query, contains('title=My%20Recording'));
  });

  test('percent-encodes other filter values too', () async {
    await repo.listRecordings(
      'p-1',
      filter: (
        genreId: null,
        subcategoryId: null,
        storytellerId: 's=2',
        userId: 'u&1',
        onlyNeedsCleaning: false,
      ),
    );

    expect(requested.queryParameters['user_id'], 'u&1');
    expect(requested.queryParameters['storyteller_id'], 's=2');
  });

  test('sends the genre, the subcategory and the cleaning switch', () async {
    await repo.listRecordings(
      'p-1',
      filter: (
        genreId: 'g&1',
        subcategoryId: 's-1',
        storytellerId: null,
        userId: null,
        onlyNeedsCleaning: true,
      ),
    );

    expect(requested.queryParameters['genre_id'], 'g&1');
    expect(requested.queryParameters['subcategory_id'], 's-1');
    expect(requested.queryParameters['cleaning_status'], 'needs_cleaning');
  });

  test('sends the search only when there is one', () async {
    await repo.listRecordings('p-1');
    expect(requested.queryParameters.containsKey('search'), isFalse);

    await repo.listRecordings('p-1', search: 'a&b hunter');
    expect(requested.queryParameters['search'], 'a&b hunter');
  });

  test('past 200 letters, sends the first 200, whole', () async {
    final long = '${'h' * 199}😀${'x' * 50}';

    await repo.listRecordings('p-1', search: long);
    expect(requested.queryParameters['search'], '${'h' * 199}😀');

    await repo.countRecordings('p-1', search: long);
    expect(requested.queryParameters['search'], '${'h' * 199}😀');
  });
}
