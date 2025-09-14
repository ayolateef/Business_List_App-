import 'package:hive/hive.dart';



part 'bookings.g.dart';

@HiveType(typeId: 2)
class Booking {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String slotId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String businessId;

  @HiveField(4)
  final String locationId;

  @HiveField(5)
  final DateTime bookingTime;

  Booking({
    required this.id,
    required this.slotId,
    required this.userId,
    required this.businessId,
    required this.locationId,
    required this.bookingTime,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? 'booking_${DateTime.now().millisecondsSinceEpoch}',
      slotId: json['slotId'] ?? '',
      userId: json['userId'] ?? '',
      businessId: json['businessId'] ?? '',
      locationId: json['locationId'] ?? '',
      bookingTime: DateTime.parse(json['bookingTime'] ?? DateTime.now().toIso8601String()),
    );
  }
}