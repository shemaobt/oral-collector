import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/admin/data/repositories/admin_repository.dart';

class _MockClient extends Mock implements AuthenticatedClient {}

Map<String, Object?> _sent(
  String id,
  String name, {
  required String language,
  int members = 0,
  int recordings = 0,
  double seconds = 0,
}) => {
  'id': id,
  'name': name,
  'language_id': 'lang-$id',
  'description': null,
  'created_at': '2026-11-01T12:00:00Z',
  'language_name': language,
  'language_code': 'abc',
  'member_count': members,
  'recording_count': recordings,
  'total_duration_seconds': seconds,
  'storyteller_count': 0,
};

void main() {
  test('every project of the platform comes back in the order sent, with its '
      'language and counts', () async {
    final client = _MockClient();
    when(() => client.get('/api/oc/admin/projects')).thenAnswer(
      (_) async => http.Response(
        jsonEncode([
          _sent(
            'mine',
            'Acts',
            language: 'Kosraean',
            members: 8,
            recordings: 124,
            seconds: 40200,
          ),
          _sent(
            'theirs',
            'Genesis',
            language: 'Tok Pisin',
            members: 2,
            recordings: 3,
            seconds: 95.5,
          ),
          _sent('empty', 'Ruth', language: 'Hiri Motu'),
        ]),
        200,
      ),
    );
    final repo = AdminRepositoryImpl(
      client: client,
      reporter: const NoopErrorReporter(),
    );

    final projects = await repo.fetchAllProjects();

    expect(
      [
        for (final p in projects)
          (
            p.id,
            p.name,
            p.languageName,
            p.memberCount,
            p.recordingCount,
            p.totalDurationSeconds,
          ),
      ],
      [
        ('mine', 'Acts', 'Kosraean', 8, 124, 40200.0),
        ('theirs', 'Genesis', 'Tok Pisin', 2, 3, 95.5),
        ('empty', 'Ruth', 'Hiri Motu', 0, 0, 0.0),
      ],
    );
  });
}
