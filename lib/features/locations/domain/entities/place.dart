class Place {
  const Place({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.subtitle = '',
  });

  final String name;
  final String subtitle;
  final double latitude;
  final double longitude;

  String get label => subtitle.isEmpty ? name : '$name, $subtitle';

  Map<String, dynamic> toJson() => {
        'name': name,
        'subtitle': subtitle,
        'lat': latitude,
        'lon': longitude,
      };

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        name: json['name'] as String,
        subtitle: (json['subtitle'] as String?) ?? '',
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lon'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) =>
      other is Place && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
