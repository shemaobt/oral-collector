import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../data/supported_audio_formats.dart';

enum RejectionReason {
  unsupportedExtension,
  emptyFile,
  missingBytes,
  unreadableContainer,
  unsupportedCodec,
  tooLarge,
}

@immutable
class RejectedFile {
  const RejectedFile({required this.name, required this.reason});

  final String name;
  final RejectionReason reason;
}

bool isImportFileTooLarge(int bytes) => bytes > kImportFileByteLimit;

enum _Kind { didNotOpen, cannotPlay, tooLarge }

_Kind _kindOf(RejectionReason reason, bool onWeb) => switch (reason) {
  RejectionReason.tooLarge => _Kind.tooLarge,
  RejectionReason.unsupportedCodec when !onWeb => _Kind.cannotPlay,
  _ => _Kind.didNotOpen,
};

List<String> rejectionSentences(
  AppLocalizations l10n,
  List<RejectedFile> rejects, {
  required bool onWeb,
}) {
  final sentences = <String>[];
  for (final kind in _Kind.values) {
    final names = [
      for (final r in rejects)
        if (_kindOf(r.reason, onWeb) == kind) r.name,
    ];
    if (names.isEmpty) continue;
    final suffix = names.length > 5 ? '…' : '';
    final sentence = switch (kind) {
      _Kind.didNotOpen => l10n.import_didNotOpen,
      _Kind.cannotPlay => l10n.import_cannotPlay,
      _Kind.tooLarge => l10n.import_tooLarge,
    };
    sentences.add(sentence(names.length, '${names.take(5).join(', ')}$suffix'));
  }
  return sentences;
}
