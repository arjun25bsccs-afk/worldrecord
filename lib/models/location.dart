import 'parsing.dart';

/// Geographic market (or remote tier) for salary benchmarking.
class Location {
  const Location({
    this.id = '',
    this.city = '',
    this.country = '',
    this.region = '',
    this.costOfLivingIndex = 1.0,
    this.remoteFriendly = false,
  });

  /// A safe, neutral location for missing or partial data.
  const factory Location.empty() = Location;

  factory Location.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    final index = parseDouble(data['costOfLivingIndex'], 1.0);
    return Location(
      id: parseString(data['id']),
      city: parseString(data['city']),
      country: parseString(data['country']),
      region: parseString(data['region']),
      costOfLivingIndex: index > 0 ? index : 1.0,
      remoteFriendly: parseBool(data['remoteFriendly']),
    );
  }

  final String id;
  final String city;
  final String country;
  final String region;
  final double costOfLivingIndex;
  final bool remoteFriendly;

  bool get isEmpty => city.isEmpty && country.isEmpty;

  String get displayName {
    final parts = <String>[city, country].where((String part) => part.isNotEmpty);
    return parts.isEmpty ? 'Unspecified location' : parts.join(', ');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'city': city,
        'country': country,
        'region': region,
        'costOfLivingIndex': costOfLivingIndex,
        'remoteFriendly': remoteFriendly,
      };

  Location copyWith({
    String? id,
    String? city,
    String? country,
    String? region,
    double? costOfLivingIndex,
    bool? remoteFriendly,
  }) {
    return Location(
      id: id ?? this.id,
      city: city ?? this.city,
      country: country ?? this.country,
      region: region ?? this.region,
      costOfLivingIndex: costOfLivingIndex ?? this.costOfLivingIndex,
      remoteFriendly: remoteFriendly ?? this.remoteFriendly,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Location &&
          id == other.id &&
          city == other.city &&
          country == other.country &&
          region == other.region &&
          costOfLivingIndex == other.costOfLivingIndex &&
          remoteFriendly == other.remoteFriendly;

  @override
  int get hashCode => Object.hash(
        id,
        city,
        country,
        region,
        costOfLivingIndex,
        remoteFriendly,
      );

  @override
  String toString() => 'Location($displayName)';
}
