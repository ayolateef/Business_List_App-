import 'package:hive/hive.dart';
part 'business.g.dart';

@HiveType(typeId: 0)
class Business extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final List<String> locations;

  @HiveField(4)
  final String contactNumber;

  Business({
    required this.id,
    required this.name,
    required this.description,
    required this.locations,
    required this.contactNumber,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      locations: List<String>.from(json['locations'] ?? ['location_1', 'location_2', 'location_3']),
      contactNumber: json['contactNumber'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'locations': locations,
      'contactNumber': contactNumber,
    };
  }
}