import 'dart:convert';
import '../models/business.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';



class BusinessRepository {
  final Dio _dio = Dio();
  Box<Business>? _businessBox;

  Future<void> initHive() async {
    // Hive initialization moved to hive_init.dart
    _businessBox = await Hive.openBox<Business>('businesses');
  }

  Future<List<Business>> fetchBusinesses() async {
    try {
      // Simulate API call with local JSON
      final jsonString = '''
    [
        {"biz_name": "Glow & Go Salon", "bss_location": "Atlanta", "contct_no": "+1 404 123 4567"},
        {"biz_name": "Fresh Cuts Barbershop", "bss_location": "Lagos", "contct_no": "+234 802 555 1212"},
        {"biz_name": "Chef Ama Private Kitchen", "bss_location": "Accra", "contct_no": "+233 24 888 9999"},
        {"biz_name": "TechTrend Innovations", "bss_location": "Nairobi", "contct_no": "+254 712 345 678"},
        {"biz_name": "Urban Fitness Hub", "bss_location": "Cape Town", "contct_no": "+27 21 987 6543"},
        {"biz_name": "Starlight Bakery", "bss_location": "London", "contct_no": "+44 20 1234 5678"},
        {"biz_name": "GreenLeaf Spa", "bss_location": "New York", "contct_no": "+1 212 555 7890"},
        {"biz_name": "Elite Auto Repairs", "bss_location": "Abuja", "contct_no": "+234 803 456 7890"}
      ]
      ''';
      final List<dynamic> jsonData = jsonDecode(jsonString);
      final businesses = jsonData.map((json) => Business.fromJson(json)).toList();

      // Cache to Hive
      if (_businessBox != null) {
        await _businessBox!.clear();
        await _businessBox!.addAll(businesses);
      }
      return businesses;
    } catch (e) {
      if (_businessBox != null && _businessBox!.isNotEmpty) {
        return _businessBox!.values.toList();
      }
      throw Exception('Failed to fetch businesses: $e');
    }
  }

  List<Business> searchBusinesses(String query, List<Business> businesses) {
    return businesses
        .where((business) =>
    business.name.toLowerCase().contains(query.toLowerCase()) ||
        business.location.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}