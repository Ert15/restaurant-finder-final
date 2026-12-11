T requiredField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('field "$key" must be $T, got ${value.runtimeType}');
}

T? optionalField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is T) return value;
  throw FormatException(
    'field "$key" must be $T or null, got ${value.runtimeType}',
  );
}

DateTime dateField(Map<String, dynamic> json, String key) {
  final text = requiredField<String>(json, key);
  final date = DateTime.tryParse(text);
  if (date == null) {
    throw FormatException('field "$key" is not a date: "$text"');
  }
  return date;
}

Map<String, dynamic> asJsonMap(Object? value, String what) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$what must be a JSON object');
}
