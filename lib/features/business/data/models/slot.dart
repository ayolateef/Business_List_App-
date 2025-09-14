import 'package:hive/hive.dart';

part 'slot.g.dart';


@HiveType(typeId: 1)
class Slot {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String businessId;

  @HiveField(2)
  final String locationId;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  final DateTime endTime;

  @HiveField(5)
  bool isAvailable;

  Slot({
    required this.id,
    required this.businessId,
    required this.locationId,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'] ?? '',
      businessId: json['business_id'] ?? '',
      locationId: json['location_id'] ?? '',
      startTime: DateTime.parse(json['start_time'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['end_time'] ?? DateTime.now().toIso8601String()),
      isAvailable: json['is_available'] ?? true,
    );
  }
}