/// Defensive JSON parsing helpers shared by Salary Scope models.
///
/// Every helper accepts `null` and unexpected runtime types so that malformed
/// local data, older exports or partial API payloads never throw while parsing.
library;

/// Returns [value] as a [String], or [fallback] when it is missing or not
/// string-like. Blank strings are treated as missing.
String parseString(Object? value, [String fallback = '']) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : value;
  }
  if (value is num || value is bool) return value.toString();
  return fallback;
}

/// Returns [value] as a finite [double], or [fallback] when parsing fails.
double parseDouble(Object? value, [double fallback = 0.0]) {
  if (value is num) {
    final result = value.toDouble();
    return result.isFinite ? result : fallback;
  }
  if (value is String) {
    final result = double.tryParse(value.trim());
    if (result != null && result.isFinite) return result;
  }
  return fallback;
}

/// Returns [value] as an [int], or [fallback] when parsing fails.
int parseInt(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is double && value.isFinite) return value.round();
  if (value is bool) return value ? 1 : 0;
  if (value is String) {
    final asInt = int.tryParse(value.trim());
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(value.trim());
    if (asDouble != null && asDouble.isFinite) return asDouble.round();
  }
  return fallback;
}

/// Returns [value] as a [bool], or [fallback] when parsing fails.
bool parseBool(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') return true;
    if (normalized == 'false' || normalized == '0' || normalized == 'no') return false;
  }
  return fallback;
}

/// Returns [value] as a [DateTime], or [fallback] when parsing fails.
///
/// Accepts ISO-8601 strings, epoch milliseconds or microseconds as numbers,
/// and [DateTime] instances.
DateTime? parseDateTime(Object? value, [DateTime? fallback]) {
  if (value is DateTime) return value;
  if (value is int) {
    if (value > 100000000000000) {
      return DateTime.fromMicrosecondsSinceEpoch(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  if (value is double && value.isFinite) {
    return DateTime.fromMillisecondsSinceEpoch(value.round());
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value.trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

/// Returns [value] as a [Map<String, dynamic>], or an empty map.
Map<String, dynamic> parseMap(Object? value) {
  if (value is Map) {
    return value.map((dynamic key, dynamic val) => MapEntry(key.toString(), val));
  }
  return <String, dynamic>{};
}

/// Returns [value] as a list of non-null [String]s, or an empty list.
List<String> parseStringList(Object? value) {
  if (value is Iterable) {
    return value
        .map((dynamic item) => parseString(item))
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

/// Returns [value] as a list of [Map<String, dynamic>]s, or an empty list.
List<Map<String, dynamic>> parseMapList(Object? value) {
  if (value is Iterable) {
    return value
        .map((dynamic item) => parseMap(item))
        .where((Map<String, dynamic> item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <Map<String, dynamic>>[];
}

/// Clamps [value] into the inclusive [min]..[max] range.
num clampNum(num value, num min, num max) {
  if (value < min) return min;
  if (value > max) return max;
  return value;
}
