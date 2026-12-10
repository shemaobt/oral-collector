import 'package:http/http.dart' as http;

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/app_exception.dart' show ParseException;
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/authenticated_client.dart';
import '../../../../core/network/error_boundary.dart'
    show guard, throwForResponse;
import '../../../../core/network/response_decoder.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/serialization/parse_list.dart';
import '../../../../core/serialization/safe_read.dart';
import '../../domain/entities/recording_filter.dart';
import '../../domain/entities/review_flag.dart';
import '../../domain/entities/server_recording.dart';
import '../../domain/entities/split_segment_request.dart';
import '../../domain/entities/split_status.dart';
import '../../domain/entities/update_recording_request.dart';
import '../../domain/repositories/recording_api_repository.dart';

const _searchMaxLength = 200;

String _clipped(String search) =>
    String.fromCharCodes(search.runes.take(_searchMaxLength));

class RecordingApiRepositoryImpl implements RecordingApiRepository {
  final AuthenticatedClient _client;
  final ErrorReporter _reporter;

  RecordingApiRepositoryImpl({
    required AuthenticatedClient client,
    required ErrorReporter reporter,
  }) : _client = client,
       _reporter = reporter;

  @override
  Future<ServerRecording> getRecording(String serverId) async {
    final response = await _client.get('/api/oc/recordings/$serverId');
    return ServerRecording.fromJson(decodeObject(response));
  }

  @override
  Future<SignedDownload> downloadUrl(String serverId) => guard(() async {
    final response = await _client.get(
      '/api/oc/recordings/$serverId/download-url',
    );
    final signed = decodeObject(response);
    return (
      url: readString(signed, 'download_url'),
      filename: readString(signed, 'filename'),
    );
  });

  @override
  Future<List<ServerRecording>> listRecordings(
    String projectId, {
    int offset = 0,
    int limit = 50,
    String? title,
    String? uploadStatus,
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async {
    final params = <String, String>{
      'project_id': projectId,
      'offset': '$offset',
      'limit': '$limit',
      if (title != null && title.isNotEmpty) 'title': title,
      'upload_status': ?uploadStatus,
      if (anyReviewFlag) 'any_review_flag': 'true',
      'genre_id': ?filter.genreId,
      'subcategory_id': ?filter.subcategoryId,
      'storyteller_id': ?filter.storytellerId,
      'user_id': ?filter.userId,
      if (filter.onlyNeedsCleaning) 'cleaning_status': 'needs_cleaning',
      if (search.isNotEmpty) 'search': _clipped(search),
    };
    // encodeComponent, not encodeQueryComponent: the latter writes a space as
    // `+`, which only means space in form-encoded bodies. `%20` is unambiguous
    // to any parser, and every default recording title contains a space.
    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    final response = await _client.get('/api/oc/recordings?$query');
    return parseList(
      decodeList(response),
      ServerRecording.fromJson,
      context: 'listRecordings',
      onSkip: _reporter.parseSkipSink(context: 'listRecordings'),
    );
  }

  @override
  Future<int> countRecordings(
    String projectId, {
    bool anyReviewFlag = false,
    RecordingFilter filter = noRecordingFilter,
    String search = '',
  }) async {
    final query = Uri(
      queryParameters: {
        'project_id': projectId,
        if (anyReviewFlag) 'any_review_flag': 'true',
        'genre_id': ?filter.genreId,
        'subcategory_id': ?filter.subcategoryId,
        'storyteller_id': ?filter.storytellerId,
        'user_id': ?filter.userId,
        if (filter.onlyNeedsCleaning) 'cleaning_status': 'needs_cleaning',
        if (search.isNotEmpty) 'search': _clipped(search),
      },
    ).query;
    final response = await _client.get('/api/oc/recordings/count?$query');
    return readInt(decodeObject(response), 'count');
  }

  @override
  Future<void> deleteRecording(String serverId) async {
    final response = await _client.delete('/api/oc/recordings/$serverId');
    final status = response.statusCode;
    if (status == 200 || status == 204 || status == 404) return;
    throwForResponse(response);
  }

  @override
  Future<UpdateRecordingOutcome> updateRecording(
    String serverId,
    UpdateRecordingRequest request,
  ) async {
    final response = await _client.patch(
      '/api/oc/recordings/$serverId',
      body: request.toJson(),
    );
    guardResponse(response);
    if (response.statusCode == 403) {
      throw const ForbiddenException();
    }
    // The backend deduplicates on (project_id, title). A rename onto a taken
    // title must stay distinguishable: callers save locally on a plain `false`,
    // which would leave the device disagreeing with the server. (ENG-71)
    if (response.statusCode == 409) {
      throwForResponse(response);
    }
    final success = response.statusCode == 200;
    return (
      success: success,
      reviewFlags: success ? _reviewFlagsOf(response) : null,
    );
  }

  /// Only the flags are read back out of an accepted write, never the whole
  /// [ServerRecording]: that factory force-casts, and a throw here would turn a
  /// save the server already committed into a failure the user is told about
  /// (ENG-379). A body that is not an object gives up on the flags and says so
  /// with null.
  List<ReviewFlag>? _reviewFlagsOf(http.Response response) {
    try {
      return readReviewFlagsOrNull(decodeObject(response));
    } on FormatException {
      return null;
    } on ParseException {
      return null;
    }
  }

  @override
  Future<void> splitRecording({
    required String serverId,
    required List<SplitSegmentRequest> segments,
  }) async {
    final response = await _client.post(
      '/api/oc/recordings/$serverId/split',
      body: {'segments': segments.map((s) => s.toJson()).toList()},
    );
    guardResponse(response);
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 202) {
      throw Exception(
        'Split failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  @override
  Future<SplitStatus> splitStatus(String serverId) => guard(
    () async => SplitStatus.fromJson(
      decodeObject(
        await _client.get('/api/oc/recordings/$serverId/split-status'),
      ),
    ),
  );
}
