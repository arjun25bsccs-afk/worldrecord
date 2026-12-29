import 'parsing.dart';

/// Actionable, role-aware guidance shown alongside a [BenchmarkResult].
class NegotiationTip {
  const NegotiationTip({
    this.id = '',
    this.title = '',
    this.description = '',
    this.category = 'general',
    this.priority = 3,
    this.suggestedScript = '',
    this.applicableRoles = const <String>[],
  });

  const factory NegotiationTip.empty() = NegotiationTip;

  factory NegotiationTip.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    final priority = parseInt(data['priority'], 3).clamp(1, 5).toInt();
    return NegotiationTip(
      id: parseString(data['id']),
      title: parseString(data['title']),
      description: parseString(data['description']),
      category: parseString(data['category'], 'general'),
      priority: priority,
      suggestedScript: parseString(data['suggestedScript']),
      applicableRoles: parseStringList(data['applicableRoles']),
    );
  }

  final String id;
  final String title;
  final String description;
  final String category;
  final int priority;
  final String suggestedScript;
  final List<String> applicableRoles;

  bool get isEmpty => title.isEmpty && description.isEmpty;

  bool appliesTo(String roleTitle) {
    if (applicableRoles.isEmpty) return true;
    final target = roleTitle.trim().toLowerCase();
    if (target.isEmpty) return true;
    return applicableRoles.any(
      (String role) => target.contains(role.trim().toLowerCase()),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'suggestedScript': suggestedScript,
        'applicableRoles': applicableRoles,
      };

  NegotiationTip copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? priority,
    String? suggestedScript,
    List<String>? applicableRoles,
  }) {
    final nextPriority = (priority ?? this.priority).clamp(1, 5).toInt();
    return NegotiationTip(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: nextPriority,
      suggestedScript: suggestedScript ?? this.suggestedScript,
      applicableRoles: applicableRoles ?? this.applicableRoles,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NegotiationTip &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          category == other.category &&
          priority == other.priority &&
          suggestedScript == other.suggestedScript &&
          _sameList(applicableRoles, other.applicableRoles);

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        category,
        priority,
        suggestedScript,
        Object.hashAll(applicableRoles),
      );

  @override
  String toString() => 'NegotiationTip($title, priority $priority)';

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
