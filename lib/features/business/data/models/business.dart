import 'package:hive/hive.dart';
part 'business.g.dart';

@HiveType(typeId: 0)
class Business {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String location;

  @HiveField(2)
  final String contactNumber;

  Business({required this.name, required this.location, required this.contactNumber});

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      name: json['biz_name'] ?? '',
      location: json['bss_location'] ?? '',
      contactNumber: json['contct_no'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'biz_name': name,
    'bss_location': location,
    'contct_no': contactNumber,
  };
}