const _opener = 'from';
const _projectPage = 'project';

String storytellerFormLocation(
  String projectId, {
  String? storytellerId,
  bool fromProjectPage = false,
}) {
  final form = storytellerId == null ? 'new' : '$storytellerId/edit';
  final query = fromProjectPage ? '?$_opener=$_projectPage' : '';
  return '/project/$projectId/storytellers/$form$query';
}

bool openedFromProjectPage(Uri location) =>
    location.queryParameters[_opener] == _projectPage;

String storytellerFormOpener(
  String projectId, {
  bool fromProjectPage = false,
}) => '/project/$projectId/${fromProjectPage ? 'settings' : 'storytellers'}';
