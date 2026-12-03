enum UploadStopCause {
  noNetwork('no_network'),
  projectRefused('project_refused'),
  other('other');

  const UploadStopCause(this.stored);

  final String stored;
}

UploadStopCause? uploadStopCauseOf(String? stored) {
  for (final cause in UploadStopCause.values) {
    if (cause.stored == stored) return cause;
  }
  return null;
}
