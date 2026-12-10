import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/features/project/data/providers.dart';
import 'package:oral_collector/features/project/data/repositories/stats_repository_impl.dart';
import 'package:oral_collector/features/project/presentation/notifiers/stats_notifier.dart';

class _MockClient extends Mock implements AuthenticatedClient {}

void main() {
  late _MockClient client;
  late ProviderContainer container;

  setUp(() {
    client = _MockClient();
    container = ProviderContainer(
      overrides: [
        statsRepositoryProvider.overrideWithValue(
          StatsRepositoryImpl(client: client),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  void serverAnswers(
    int status, [
    List<Map<String, dynamic>> genres = const [],
  ]) {
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response(
        jsonEncode({'genres': genres, 'subcategories': <dynamic>[]}),
        status,
      ),
    );
  }

  Future<void> fetch([String projectId = 'p-1']) =>
      container.read(statsNotifierProvider.notifier).fetchGenreStats(projectId);

  test('a 500 keeps the hours already held', () async {
    serverAnswers(200, [
      {'genre_id': 'g-1', 'duration_seconds': 90.0, 'recording_count': 2},
    ]);
    await fetch();

    serverAnswers(500);
    await fetch();

    final state = container.read(statsNotifierProvider);
    expect(state.genreStats['g-1']!.totalDurationSeconds, 90);
    expect(state.answeredFor, 'p-1');
    expect(state.isLoading, isFalse);
  });

  test('a 500 with nothing held leaves the project unanswered', () async {
    serverAnswers(500);
    await fetch();

    final state = container.read(statsNotifierProvider);
    expect(state.answeredFor, isNull);
    expect(state.isLoading, isFalse);
  });

  test('a 500 for another project does not keep the previous one', () async {
    serverAnswers(200, [
      {'genre_id': 'g-1', 'duration_seconds': 90.0, 'recording_count': 2},
    ]);
    await fetch();

    serverAnswers(500);
    await fetch('p-2');

    final state = container.read(statsNotifierProvider);
    expect(state.genreStats, isEmpty);
    expect(state.answeredFor, isNull);
  });

  test('a 200 with no recordings is an answer of no hours', () async {
    serverAnswers(200);
    await fetch();

    final state = container.read(statsNotifierProvider);
    expect(state.answeredFor, 'p-1');
    expect(state.genreStats, isEmpty);
  });
}
