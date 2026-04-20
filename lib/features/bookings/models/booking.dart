class Booking {
  final String id;
  final String tripId;
  final String destination;
  final int travelers;
  final double baseAmount;
  final double tax;
  final double total;
  final DateTime bookedAt;

  const Booking({
    required this.id,
    required this.tripId,
    required this.destination,
    required this.travelers,
    required this.baseAmount,
    required this.tax,
    required this.total,
    required this.bookedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'destination': destination,
        'travelers': travelers,
        'baseAmount': baseAmount,
        'tax': tax,
        'total': total,
        'bookedAt': bookedAt.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        destination: json['destination'] as String,
        travelers: (json['travelers'] as num).toInt(),
        baseAmount: (json['baseAmount'] as num).toDouble(),
        tax: (json['tax'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        bookedAt: DateTime.parse(json['bookedAt'] as String),
      );
}
