
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/bookings.dart';
import '../models/pending_bookings.dart';
import '../models/slot.dart';


class BookingRepository {
  final Dio _dio;
  Box<Slot>? _slotBox;
  Box<Booking>? _bookingBox;
  Box<PendingBooking>? _pendingBox;
  final Random _random = Random();

  BookingRepository() : _dio = Dio() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['Authorization'] = 'Bearer mock_token';
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          try {
            await Future.delayed(Duration(seconds: 1));
            e.requestOptions.headers['Authorization'] = 'Bearer new_mock_token';
            return handler.resolve(await _dio.fetch(e.requestOptions));
          } catch (_) {
            return handler.next(e);
          }
        }
        return handler.next(e);
      },
    ));
  }

  Future<bool> _isOffline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult == ConnectivityResult.none;
  }

  Future<void> initHive() async {
    _slotBox = await Hive.openBox<Slot>('slots');
    _bookingBox = await Hive.openBox<Booking>('bookings');
    _pendingBox = await Hive.openBox<PendingBooking>('pending_bookings');
  }

  Future<List<String>> getLocations(String businessId) async {
    try {
      // Lists for generating realistic location names
      final cities = ['New York', 'Los Angeles', 'Chicago', 'Miami', 'Seattle', 'Boston', 'Austin', 'Denver'];
      final streets = ['Main St', 'Park Ave', 'Broadway', 'Elm St', 'Cedar Rd', 'Oak Lane', 'Maple Dr', 'Pine St'];

      // Generate a random number of locations (2 to 5)
      final locationCount = 2 + _random.nextInt(4);
      final locations = List.generate(locationCount, (index) {
        final city = cities[_random.nextInt(cities.length)];
        final street = streets[_random.nextInt(streets.length)];
        final streetNumber = 100 + _random.nextInt(900); // Random number between 100 and 999
        return '$streetNumber $street, $city';
      });

      return locations;
    } catch (e) {
      throw Exception('Failed to fetch locations: $e');
    }
  }

  Future<List<Slot>> getAvailableSlots(String businessId, String locationId) async {
    try {
      final mockSlots = [
        Slot(
          id: 'slot_1',
          businessId: businessId,
          locationId: locationId,
          startTime: DateTime.now().add(Duration(hours: 1)),
          endTime: DateTime.now().add(Duration(hours: 2)),
          isAvailable: true,
        ),
        Slot(
          id: 'slot_2',
          businessId: businessId,
          locationId: locationId,
          startTime: DateTime.now().add(Duration(hours: 3)),
          endTime: DateTime.now().add(Duration(hours: 4)),
          isAvailable: true,
        ),
      ];
      if (_slotBox != null) {
        await _slotBox!.clear();
        for (var slot in mockSlots) {
          await _slotBox!.put(slot.id, slot);
        }
      }
      return mockSlots;
    } catch (e) {
      if (_slotBox != null && _slotBox!.isNotEmpty) {
        return _slotBox!.values.toList();
      }
      throw Exception('Failed to fetch slots: $e');
    }
  }

  Future<bool> checkSlotAvailability(String slotId, String businessId, String locationId) async {
    try {
      if (_slotBox != null) {
        final slot = _slotBox!.values.firstWhere(
              (s) => s.id == slotId,
          orElse: () => Slot(
            id: slotId,
            businessId: businessId,
            locationId: locationId,
            startTime: DateTime.now(),
            endTime: DateTime.now().add(Duration(hours: 1)),
            isAvailable: false,
          ),
        );
        return slot.isAvailable;
      }
      return true; // Assume available for mock
    } catch (e) {
      throw Exception('Failed to check slot availability: $e');
    }
  }

  Future<void> storePendingBooking(PendingBooking booking) async {
    if (_pendingBox != null) {
      await _pendingBox!.put(booking.id, booking);
    } else {
      throw Exception('Pending bookings box not initialized');
    }
  }

  Future<Booking> bookSlot(String slotId, String userId, String businessId, String locationId) async {
    if (await _isOffline()) {
      final pending = PendingBooking(
        id: 'offline_${DateTime.now().millisecondsSinceEpoch}',
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        createdAt: DateTime.now(),
        status: 'pending',
      );
      await storePendingBooking(pending);
      final booking = Booking(
        id: pending.id,
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        bookingTime: DateTime.now(),
      );
      await _bookingBox!.put(booking.id, booking);
      final slot = _slotBox!.values.firstWhere((s) => s.id == slotId);
      slot.isAvailable = false;
      await _slotBox!.put(slot.id, slot);
      return booking;
    }

    try {
      final response = {
        'id': 'booking_${DateTime.now().millisecondsSinceEpoch}',
        'slotId': slotId,
        'userId': userId,
        'businessId': businessId,
        'locationId': locationId,
        'bookingTime': DateTime.now().toIso8601String(),
      };
      final booking = Booking.fromJson(response);
      if (_bookingBox != null) {
        await _bookingBox!.put(booking.id, booking);
      }
      if (_slotBox != null) {
        final slot = _slotBox!.values.firstWhere((s) => s.id == slotId);
        slot.isAvailable = false;
        await _slotBox!.put(slot.id, slot);
      }
      return booking;
    } catch (e) {
      throw Exception('Failed to book slot: $e');
    }
  }
}