import 'package:flutter/material.dart';

import '../../../core/platform/file_source.dart';
import '../../storyteller/domain/entities/storyteller.dart';

class FileImportEntry {
  FileImportEntry({
    required this.id,
    required this.path,
    required this.fileName,
    required this.sizeBytes,
    required this.format,
    required this.durationSeconds,
    this.source,
    this.genreId,
    this.subcategoryId,
    this.registerId,
    this.storyteller,
    String? initialDescription,
  }) : recordedAt = DateTime.now(),
       descriptionController = TextEditingController(
         text: initialDescription ?? '',
       );

  final String id;
  final String path;
  final String fileName;
  final int sizeBytes;
  final String format;
  final double durationSeconds;
  final FileSource? source;
  final DateTime recordedAt;

  String? genreId;
  String? subcategoryId;
  String? registerId;
  Storyteller? storyteller;

  final TextEditingController descriptionController;

  String? get storytellerId => storyteller?.id;

  void dispose() {
    descriptionController.dispose();
    source?.dispose();
  }
}
