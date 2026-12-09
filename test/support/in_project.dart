import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oral_collector/features/project/domain/entities/project.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_notifier.dart';
import 'package:oral_collector/features/project/presentation/notifiers/project_state.dart';

class _InProject extends ProjectNotifier {
  _InProject(this._id);

  final String _id;

  @override
  ProjectState build() => ProjectState(
    activeProject: Project(id: _id, name: 'P', languageId: 'pt'),
  );
}

Override inProject(String id) =>
    projectNotifierProvider.overrideWith(() => _InProject(id));
