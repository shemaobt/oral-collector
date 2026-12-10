import '../../../core/errors/app_exception.dart';
import '../../../core/network/error_boundary.dart' show guard;
import 'file_import_entry.dart';

/// Processa cada entrada ainda não concluída chamando [saveOne], registrando
/// cada sucesso em [completedIds]. Assim, um retry após falha parcial reprocessa
/// apenas as entradas pendentes, sem reenviar as já concluídas.
Future<void> runImportSave(
  List<FileImportEntry> entries,
  Set<String> completedIds,
  Future<void> Function(FileImportEntry entry) saveOne, {
  void Function(int completedCount)? onProgress,
  void Function(FileImportEntry entry, Object error, StackTrace stack)?
  onRefused,
}) async {
  for (final entry in entries) {
    if (completedIds.contains(entry.id)) continue;
    try {
      await guard(() => saveOne(entry));
    } catch (e, st) {
      final sharedByAll =
          e is NetworkException ||
          e is TimeoutException ||
          e is UnauthorizedException;
      if (onRefused == null || sharedByAll) rethrow;
      onRefused(entry, e, st);
      continue;
    }
    completedIds.add(entry.id);
    onProgress?.call(completedIds.length);
  }
}
