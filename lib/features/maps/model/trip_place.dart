class TripPlace {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String note;

  const TripPlace({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.note,
  });

  TripPlace copyWith({String? name, String? address, double? latitude, double? longitude, String? note}) {
    return TripPlace(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'note': note,
      };

  factory TripPlace.fromJson(Map<String, dynamic> json) => TripPlace(
        name: json['name'] as String,
        address: json['address'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        note: json['note'] as String? ?? '',
      );
}
