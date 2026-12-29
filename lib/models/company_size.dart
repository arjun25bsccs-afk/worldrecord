import 'parsing.dart';

/// Employee-count band for the company in a salary benchmark.
class CompanySize {
  const CompanySize({
    this.id = '',
    this.label = '',
    this.minEmployees = 0,
    this.maxEmployees = 0,
  });

  const factory CompanySize.empty() = CompanySize;

  factory CompanySize.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    final min = parseInt(data['minEmployees']).clamp(0, 10000000);
    final max = parseInt(data['maxEmployees']).clamp(0, 10000000);
    final normalizedMax = max < min ? min : max;
    return CompanySize(
      id: parseString(data['id']),
      label: parseString(data['label'], '${min}+ employees'),
      minEmployees: min,
      maxEmployees: normalizedMax,
    );
  }

  final String id;
  final String label;
  final int minEmployees;
  final int maxEmployees;

  bool get isEmpty => label.isEmpty && id.isEmpty;

  String get displayName =>
      label.isNotEmpty ? label : 'Unspecified company size';

  bool contains(int employees) =>
      employees >= minEmployees && employees <= maxEmployees;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'minEmployees': minEmployees,
        'maxEmployees': maxEmployees,
      };

  CompanySize copyWith({
    String? id,
    String? label,
    int? minEmployees,
    int? maxEmployees,
  }) {
    final min = minEmployees ?? this.minEmployees;
    final max = maxEmployees ?? this.maxEmployees;
    return CompanySize(
      id: id ?? this.id,
      label: label ?? this.label,
      minEmployees: min,
      maxEmployees: max < min ? min : max,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompanySize &&
          id == other.id &&
          label == other.label &&
          minEmployees == other.minEmployees &&
          maxEmployees == other.maxEmployees;

  @override
  int get hashCode => Object.hash(id, label, minEmployees, maxEmployees);

  @override
  String toString() => 'CompanySize($displayName)';
}
