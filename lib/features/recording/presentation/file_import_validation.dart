import '../../../shared/utils/recording_description.dart';
import 'file_import_entry.dart';

bool isImportEntryValid(FileImportEntry entry) =>
    isDescriptionSufficient(entry.descriptionController.text);
