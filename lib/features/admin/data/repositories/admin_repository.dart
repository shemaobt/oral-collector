import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/authenticated_client.dart';
import '../../../../core/network/response_decoder.dart';
import '../../../../core/observability/error_reporter.dart';
import '../../../../core/serialization/parse_list.dart';
import '../../../project/domain/entities/project.dart';
import '../../../recording/domain/entities/recording.dart';
import '../../domain/entities/admin_stats.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AuthenticatedClient _client;
  final ErrorReporter _reporter;

  AdminRepositoryImpl({
    required AuthenticatedClient client,
    required ErrorReporter reporter,
  }) : _client = client,
       _reporter = reporter;

  @override
  Future<AdminStats> fetchStats() async {
    final response = await _client.get('/api/oc/admin/stats');
    return AdminStats.fromJson(decodeObject(response));
  }

  @override
  Future<List<Project>> fetchAllProjects() async {
    final response = await _client.get('/api/oc/admin/projects');
    return parseList(
      decodeList(response),
      Project.fromJson,
      context: 'fetchAllProjects',
      onSkip: _reporter.parseSkipSink(context: 'fetchAllProjects'),
    );
  }

  @override
  Future<List<Recording>> fetchCleaningQueue() async {
    final response = await _client.get('/api/oc/admin/cleaning-queue');
    return parseList(
      decodeList(response),
      Recording.fromJson,
      context: 'fetchCleaningQueue',
      onSkip: _reporter.parseSkipSink(context: 'fetchCleaningQueue'),
    );
  }

  @override
  Future<void> triggerClean(String recordingId) async {
    final response = await _client.post(
      '/api/oc/recordings/$recordingId/clean',
    );
    guardResponse(response);
    if (response.statusCode != 200 && response.statusCode != 202) {
      throw Exception('Failed to trigger cleaning: ${response.body}');
    }
  }
}
