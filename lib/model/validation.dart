String requiredText(String value, String field) {
  final clean = value.trim();
  if (clean.isEmpty) throw ArgumentError('$field cannot be empty');
  return clean;
}
