/// Partial-update body for PATCH /api/projects/{id}. A null field is omitted
/// from the wire (left untouched); [clearDescription] sends an explicit null to
/// clear the description.
class ProjectUpdate {
  final String? name;
  final String? description;
  final bool clearDescription;
  final String? languageId;

  const ProjectUpdate({
    this.name,
    this.description,
    this.clearDescription = false,
    this.languageId,
  });

  bool get isEmpty =>
      name == null &&
      description == null &&
      !clearDescription &&
      languageId == null;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (name != null) json['name'] = name;
    if (languageId != null) json['language_id'] = languageId;
    if (clearDescription) {
      json['description'] = null;
    } else if (description != null) {
      json['description'] = description;
    }
    return json;
  }
}
