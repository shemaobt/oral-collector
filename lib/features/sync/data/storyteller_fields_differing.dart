const _storytellerFields = ['name', 'sex', 'age', 'location', 'dialect'];
const _clearedAs = {'location': '', 'dialect': ''};

Map<String, dynamic> storytellerFieldsDiffering(
  Map<String, dynamic> sent,
  Map<String, dynamic> answered,
) => {
  for (final field in _storytellerFields)
    if (answered.containsKey(field) &&
        _blankAsNull(sent[field]) != _blankAsNull(answered[field]))
      field: sent[field] ?? _clearedAs[field],
};

Object? _blankAsNull(Object? value) => value == '' ? null : value;
