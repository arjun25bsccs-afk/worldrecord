import 'parsing.dart';

/// Years-of-experience bucket used to group salary benchmarks.
class ExperienceRange {
  const ExperienceRange({
    this.minYears = 0,
    this.maxYears = 0,
    this.label = '',
  });

  const factory ExperienceRange.empty() = ExperienceRange;

  factory ExperienceRange.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    final min = parseInt(data['minYears']).clamp(0, 60);
    final max = parseInt(data['maxYears']).clamp(0, 60);
    final normalizedMax = max < min ? min : max;
    return ExperienceRange(
      minYears: min,
      maxYears: normalizedMax,
      label: parseString(data['label'], '${min}–${normalizedMax} years'),
    );
  }

  final int minYears;
  final int maxYears;
  final String label;

  bool get isValid => maxYears >= minYears && maxYears > 0;

  String get displayName =>
      label.isNotEmpty ? label : '${minYears}–${maxYears} years';

  bool contains(int years) => years >= minYears && years <= maxYears;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'minYears': minYears,
        'maxYears': maxYears,
        'label': label,
      };

  ExperienceRange copyWith({
    int? minYears,
    int? maxYears,
    String? label,
  }) {
    final min = minYears ?? this.minYears;
    final max = maxYears ?? this.maxYears;
    return ExperienceRange(
      minYears: min,
      maxYears: max < min ? min : max,
      label: label ?? this.label,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExperienceRange &&
          minYears == other.minYears &&
          maxYears == other.maxYears &&
          label == other.label;

  @override
  int get hashCode => Object.hash(minYears, maxYears, label);

  @override
  String toString() => 'ExperienceRange($displayName)';
}
