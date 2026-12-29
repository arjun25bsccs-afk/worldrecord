import 'parsing.dart';

/// A job title / role used as a benchmarking filter.
class JobRole {
  const JobRole({
    this.id = '',
    this.title = '',
    this.family = '',
    this.level = '',
    this.description = '',
  });

  /// A safe, neutral role for missing or partial data.
  const factory JobRole.empty() = JobRole;

  factory JobRole.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    return JobRole(
      id: parseString(data['id']),
      title: parseString(data['title']),
      family: parseString(data['family']),
      level: parseString(data['level']),
      description: parseString(data['description']),
    );
  }

  final String id;
  final String title;
  final String family;
  final String level;
  final String description;

  bool get isEmpty => title.isEmpty && family.isEmpty;

  String get displayName {
    if (title.isEmpty) return 'Unspecified role';
    if (level.isEmpty) return title;
    return '$title ($level)';
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'family': family,
        'level': level,
        'description': description,
      };

  JobRole copyWith({
    String? id,
    String? title,
    String? family,
    String? level,
    String? description,
  }) {
    return JobRole(
      id: id ?? this.id,
      title: title ?? this.title,
      family: family ?? this.family,
      level: level ?? this.level,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobRole &&
          id == other.id &&
          title == other.title &&
          family == other.family &&
          level == other.level &&
          description == other.description;

  @override
  int get hashCode => Object.hash(id, title, family, level, description);

  @override
  String toString() => 'JobRole($displayName)';
}
