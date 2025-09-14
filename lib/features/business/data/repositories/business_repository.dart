
import '../models/bookings.dart';


import 'package:hive/hive.dart';
import 'dart:math';
import '../models/business.dart';

import 'dart:math';
import 'package:hive/hive.dart';
import '../models/business.dart';

class BusinessRepository {
  Box<Business>? _box;
  final Random _random = Random();

  Future<void> initHive() async {
    _box = await Hive.openBox<Business>('businesses');
  }

  List<Map<String, dynamic>> _generateRandomBusinesses(int count) {
    final cities = ['Tokyo', 'London', 'New York', 'Paris', 'Sydney'];
    final types = ['Restaurant', 'Cafe', 'Gym', 'Spa', 'Shop'];
    return List.generate(count, (index) => {
      'biz_name': '${types[_random.nextInt(types.length)]} ${index + 1}',
      'bss_location': cities[_random.nextInt(cities.length)],
      'contct_no': '+123456789${index.toString().padLeft(2, '0')}',
    });
  }

  Future<List<Business>> fetchBusinesses() async {
    try {
      final jsonData = _generateRandomBusinesses(10);
      final businesses = jsonData.map((json) => Business.fromJson(json)).toList();

      if (_box != null) {
        await _box!.clear();
        await _box!.addAll(businesses);
      }
      return businesses;
    } catch (e) {
      if (_box != null && _box!.isNotEmpty) {
        return _box!.values.toList();
      }
      throw Exception('Failed to fetch businesses: $e');
    }
  }

  List<Business> searchBusinesses(String query, List<Business> businesses) {
    if (query.isEmpty) return businesses;
    return businesses.where((business) {
      return business.name.toLowerCase().contains(query.toLowerCase()) ||
          business.location.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}