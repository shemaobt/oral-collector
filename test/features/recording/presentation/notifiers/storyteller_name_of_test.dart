import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/features/recording/domain/entities/local_recording_entity.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/storyteller_names_provider.dart';
import 'package:oral_collector/features/storyteller/domain/entities/storyteller.dart';

LocalRecordingEntity _recording({String? id, String? name}) {
  final at = DateTime.utc(2026, 5, 1);
  return LocalRecordingEntity(
    id: 'r-1',
    projectId: 'p',
    genreId: 'g',
    durationSeconds: 60,
    fileSizeBytes: 1,
    format: 'm4a',
    localFilePath: '/tmp/r-1.m4a',
    uploadStatus: 'local',
    cleaningStatus: 'none',
    recordedAt: at,
    createdAt: at,
    retryCount: 0,
    uploadedBytes: 0,
    storytellerId: id,
    storytellerName: name,
  );
}

final _iraci = Storyteller(
  id: 'st-1',
  projectId: 'p',
  name: 'Dona Iraci',
  sex: StorytellerSex.female,
  externalAcceptanceConfirmed: true,
  createdAt: DateTime.utc(2026, 5, 1),
);

void main() {
  test('the storyteller the page resolved wins over the row and the list', () {
    final name = storytellerNameOf(
      _recording(id: 'st-1', name: 'Old'),
      resolved: _iraci,
      names: const {'st-1': 'Listed'},
    );

    expect(name, 'Dona Iraci');
  });

  test('without a resolved one the row, then the list, gives the name', () {
    expect(
      storytellerNameOf(
        _recording(id: 'st-1', name: 'Old'),
        resolved: null,
        names: const {'st-1': 'Listed'},
      ),
      'Old',
    );
    expect(
      storytellerNameOf(
        _recording(id: 'st-1'),
        resolved: null,
        names: const {'st-1': 'Listed'},
      ),
      'Listed',
    );
  });

  test('a recording with no storyteller has no name', () {
    expect(
      storytellerNameOf(_recording(), resolved: null, names: null),
      isNull,
    );
  });
}
