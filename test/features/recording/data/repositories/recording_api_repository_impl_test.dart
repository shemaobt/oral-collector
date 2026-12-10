import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/core/errors/app_exception.dart';
import 'package:oral_collector/core/network/authenticated_client.dart';
import 'package:oral_collector/core/observability/error_reporter.dart';
import 'package:oral_collector/features/recording/data/repositories/recording_api_repository_impl.dart';
import 'package:oral_collector/features/recording/domain/entities/split_segment_request.dart';
import 'package:oral_collector/features/recording/domain/entities/split_status.dart';
import 'package:oral_collector/features/recording/domain/entities/update_recording_request.dart';

class _MockClient extends Mock implements AuthenticatedClient {}

void main() {
  late _MockClient client;
  late RecordingApiRepositoryImpl repo;

  setUp(() {
    client = _MockClient();
    repo = RecordingApiRepositoryImpl(
      client: client,
      reporter: const NoopErrorReporter(),
    );
  });

  group('splitRecording', () {
    void stubSplit(Object body, {int status = 200}) {
      when(() => client.post(any(), body: any(named: 'body'))).thenAnswer(
        (_) async =>
            http.Response(body is String ? body : jsonEncode(body), status),
      );
    }

    const segments = [
      SplitSegmentRequest(startSeconds: 0, endSeconds: 1, genreId: 'g-1'),
    ];

    test('throws UnauthorizedException on 401', () async {
      stubSplit('', status: 401);

      await expectLater(
        repo.splitRecording(serverId: 's-1', segments: segments),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('downloadUrl', () {
    void answer(int status, [Object body = '']) => when(
      () => client.get('/api/oc/recordings/s-1/download-url'),
    ).thenAnswer((_) async => http.Response(jsonEncode(body), status));

    test('is the signed address and file name the server gives', () async {
      answer(200, {'download_url': 'https://s/signed', 'filename': 'a.m4a'});

      expect(await repo.downloadUrl('s-1'), (
        url: 'https://s/signed',
        filename: 'a.m4a',
      ));
    });

    test('with no audio published it is a ConflictException', () async {
      answer(409);

      await expectLater(
        repo.downloadUrl('s-1'),
        throwsA(isA<ConflictException>()),
      );
    });

    test('with no connection it is a NetworkException', () async {
      when(
        () => client.get(any()),
      ).thenAnswer((_) async => throw http.ClientException('down'));

      await expectLater(
        repo.downloadUrl('s-1'),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('splitStatus', () {
    test('reads the division state and its parts from the status', () async {
      when(() => client.get('/api/oc/recordings/s-1/split-status')).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'recording_id': 's-1',
            'splitting_status': 'archived_after_split',
            'segment_ids': ['p-1', 'p-2'],
          }),
          200,
        ),
      );

      final status = await repo.splitStatus('s-1');

      expect(status.state, SplitState.done);
      expect(status.partIds, ['p-1', 'p-2']);
    });

    test('a status the server cannot give is a ServerException', () async {
      when(
        () => client.get(any()),
      ).thenAnswer((_) async => http.Response('', 503));

      await expectLater(
        repo.splitStatus('s-1'),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'a request that never reaches the server is a NetworkException',
      () async {
        when(
          () => client.get(any()),
        ).thenThrow(http.ClientException('XMLHttpRequest error.'));

        await expectLater(
          repo.splitStatus('s-1'),
          throwsA(isA<NetworkException>()),
        );
      },
    );
  });

  group('updateRecording', () {
    void stubPatch({int status = 200}) {
      when(
        () => client.patch(any(), body: any(named: 'body')),
      ).thenAnswer((_) async => http.Response('', status));
    }

    test('PATCHes the recording path with the request payload', () async {
      stubPatch();

      await repo.updateRecording(
        's-1',
        const UpdateRecordingRequest(
          title: 'New title',
          genreId: 'g-1',
          clearSecondary: true,
          durationSeconds: 3.5,
          fileSizeBytes: 99,
        ),
      );

      final captured = verify(
        () => client.patch(captureAny(), body: captureAny(named: 'body')),
      ).captured;
      expect(captured[0], '/api/oc/recordings/s-1');
      expect(captured[1], {
        'title': 'New title',
        'genre_id': 'g-1',
        'secondary_genre_id': null,
        'secondary_subcategory_id': null,
        'secondary_register_id': null,
        'duration_seconds': 3.5,
        'file_size_bytes': 99,
      });
    });

    test('reports success on 200', () async {
      stubPatch();

      final outcome = await repo.updateRecording(
        's-1',
        const UpdateRecordingRequest(title: 't'),
      );
      expect(outcome.success, isTrue);
    });

    test('reports failure on a non-200, non-error status', () async {
      stubPatch(status: 500);

      final outcome = await repo.updateRecording(
        's-1',
        const UpdateRecordingRequest(title: 't'),
      );
      expect(outcome.success, isFalse);
    });

    test('throws ForbiddenException on 403', () async {
      stubPatch(status: 403);

      await expectLater(
        repo.updateRecording('s-1', const UpdateRecordingRequest(title: 't')),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('throws ConflictException on 409', () async {
      // The backend deduplicates on (project_id, title): a rename onto a taken
      // title is rejected with 409. Returning false here would be indistinguish-
      // able from any other failure and callers would save locally anyway.
      stubPatch(status: 409);

      await expectLater(
        repo.updateRecording('s-1', const UpdateRecordingRequest(title: 't')),
        throwsA(isA<ConflictException>()),
      );
    });
  });

  group('deleteRecording', () {
    void stubDelete(int status) {
      when(
        () => client.delete('/api/oc/recordings/s-1'),
      ).thenAnswer((_) async => http.Response('', status));
    }

    test('throws ServerException when the server answers 500', () async {
      stubDelete(500);

      await expectLater(
        repo.deleteRecording('s-1'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('throws ValidationException when the server answers 422', () async {
      stubDelete(422);

      await expectLater(
        repo.deleteRecording('s-1'),
        throwsA(
          isA<ValidationException>().having((e) => e.statusCode, 'status', 422),
        ),
      );
    });

    for (final status in [204, 404]) {
      test('completes when the server answers $status', () async {
        stubDelete(status);

        await expectLater(repo.deleteRecording('s-1'), completes);
      });
    }
  });
}
