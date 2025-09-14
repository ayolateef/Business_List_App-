import 'package:hive/hive.dart';
import '../models/business.dart';
import 'dart:math';


class BusinessRepository {
  final Random _random = Random();
  Box<Business>? _businessBox;

  BusinessRepository() {
    initHive();
  }

  Future<void> initHive() async {
    await Hive.deleteBoxFromDisk('businesses');
    _businessBox= await Hive.openBox<Business>('businesses');
  }

  Future<List<Business>> getBusinesses() async {
    try {
      // Lists for generating realistic business names and locations
      final businessNames = [
        'Charming Coffee Shop',
        'Urban Fitness Gym',
        'Sunny Spa Retreat',
        'TechTrend Innovations',
        'Gourmet Bistro',
      ];
      final descriptions = [
        'Cozy cafe with artisanal coffee',
        'State-of-the-art fitness center',
        'Relaxing spa with premium services',
        'Cutting-edge tech solutions',
        'Fine dining with local ingredients',
      ];
      final cities = ['New York', 'Los Angeles', 'Chicago', 'Miami', 'Seattle', 'Boston', 'Austin', 'Denver'];
      final streets = ['Main St', 'Park Ave', 'Broadway', 'Elm St', 'Cedar Rd', 'Oak Lane', 'Maple Dr', 'Pine St'];

      // Generate 3–6 businesses
      final businessCount = 3 + _random.nextInt(4);
      final businesses = List.generate(businessCount, (index) {
        final locationCount = 2 + _random.nextInt(4); // 2–5 locations per business
        final locations = List.generate(locationCount, (_) {
          final city = cities[_random.nextInt(cities.length)];
          final street = streets[_random.nextInt(streets.length)];
          final streetNumber = 100 + _random.nextInt(900);
          return '$streetNumber $street, $city';
        });
        return Business(
          id: 'business_${index + 1}',
          name: businessNames[_random.nextInt(businessNames.length)],
          description: descriptions[_random.nextInt(descriptions.length)],
          locations: locations,
          contactNumber: '(555) 01${_random.nextInt(10)}-${_random.nextInt(10000).toString().padLeft(4, '0')}',
        );
      });

      if (_businessBox != null) {
        await _businessBox!.clear();
        for (var business in businesses) {
          await _businessBox!.put(business.id, business);
        }
      }
      return businesses;
    } catch (e) {
      print('Error fetching businesses: $e');
      if (_businessBox != null && _businessBox!.isNotEmpty) {
        return _businessBox!.values.toList();
      }
      throw Exception('Failed to fetch businesses: $e');
    }
  }
}