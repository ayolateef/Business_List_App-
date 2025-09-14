import 'dart:math';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/bookings.dart';
import '../models/pending_bookings.dart';
import '../models/slot.dart';


import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class BookingRepository {
  final Dio _dio;
  Box<Slot>? _slotBox;
  Box<Booking>? _bookingBox;
  Box<PendingBooking>? _pendingBox;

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

  Future<List<Slot>> fetchSlots(String businessId, String locationId) async {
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

  Future<Booking> bookSlot(String slotId, String userId, String businessId, String locationId) async {
    if (await _isOffline()) {
      final pending = PendingBooking(
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        timestamp: DateTime.now(),
      );
      await _pendingBox!.add(pending);
      final booking = Booking(
        id: 'offline_${pending.timestamp.millisecondsSinceEpoch}',
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        bookingTime: DateTime.now(),
      );
      await _bookingBox!.add(booking);
      final slot = _slotBox!.values.firstWhere((s) => s.id == slotId);
      slot.isAvailable = false;
      await _slotBox!.put(slot.id, slot);
      return booking;
    }

    try {
      // Mock API response for testing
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
        await _bookingBox!.add(booking);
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