import 'package:hive/hive.dart';

part 'pending_bookings.g.dart';

@HiveType(typeId: 2)
class PendingBooking extends HiveObject {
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
  final DateTime createdAt;

  @HiveField(6)
  final String status;

  PendingBooking({
    required this.id,
    required this.slotId,
    required this.userId,
    required this.businessId,
    required this.locationId,
    required this.createdAt,
    required this.status,
  });
}