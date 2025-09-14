import 'package:hive/hive.dart';
part 'pending_bookings.g.dart';


@HiveType(typeId: 3)
class PendingBooking {
  @HiveField(0)
  final String slotId;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String businessId;

  @HiveField(3)
  final String locationId;

  @HiveField(4)
  final DateTime timestamp;

  PendingBooking({
    required this.slotId,
    required this.userId,
    required this.businessId,
    required this.locationId,
    required this.timestamp,
  });
}