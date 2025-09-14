import 'package:flutter/foundation.dart';
import 'package:retry/retry.dart';

import '../data/models/bookings.dart';
import '../data/models/pending_bookings.dart';
import '../data/models/slot.dart';
import '../data/repositories/booking_repository.dart';

import 'package:hive/hive.dart';

import 'package:uuid/uuid.dart';
import 'package:connectivity_plus/connectivity_plus.dart';


class BookingProvider extends ChangeNotifier {
  final BookingRepository _repository;
  List<Slot> _availableSlots = [];
  List<Booking> _bookings = [];
  List<String> _locations = [];
  String? _selectedLocationId;
  bool _isLoading = false;
  String? _error;
  final _connectivity = Connectivity();

  BookingProvider(this._repository) {
    _startConnectivityCheck();
  }

  List<Slot> get availableSlots => _availableSlots;
  List<Booking> get bookings => _bookings;
  List<String> get locations => _locations;
  String? get selectedLocationId => _selectedLocationId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setLocationId(String locationId) {
    _selectedLocationId = locationId;
    notifyListeners();
  }

  Future<void> fetchLocations(String businessId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _locations = await _repository.getLocations(businessId);
      _selectedLocationId ??= _locations.isNotEmpty ? _locations[0] : null;
    } catch (e) {
      _error = e.toString();
      _locations = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchSlots(String businessId, String locationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _availableSlots = await _repository.getAvailableSlots(businessId, locationId);
    } catch (e) {
      _error = e.toString();
      _availableSlots = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> bookSlot(String slotId, String userId, String businessId, String locationId) async {
    final originalSlots = List<Slot>.from(_availableSlots);
    final slotIndex = _availableSlots.indexWhere((slot) => slot.id == slotId);
    if (slotIndex == -1) return false;

    _availableSlots[slotIndex] = Slot(
      id: slotId,
      businessId: businessId,
      startTime: _availableSlots[slotIndex].startTime,
      endTime: _availableSlots[slotIndex].endTime,
      isAvailable: false,
      locationId: locationId,
    );
    notifyListeners();

    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      final pendingBooking = PendingBooking(
        id: 'offline_${Uuid().v4()}',
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        createdAt: DateTime.now(),
        status: 'pending',
      );
      await _repository.storePendingBooking(pendingBooking);
      _bookings.add(Booking(
        id: pendingBooking.id,
        slotId: slotId,
        userId: userId,
        businessId: businessId,
        locationId: locationId,
        bookingTime: DateTime.now(),
      ));
      await fetchSlots(businessId, locationId);
      notifyListeners();
      return true;
    }

    try {
      final booking = await retry(
            () => _repository.bookSlot(slotId, userId, businessId, locationId),
        maxAttempts: 3,
        delayFactor: Duration(milliseconds: 500),
      );
      _bookings.add(booking);
      await fetchSlots(businessId, locationId);
      notifyListeners();
      return true;
    } catch (e) {
      _availableSlots = originalSlots;
      _error = 'Booking failed: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> syncPendingBookings() async {
    final box = await Hive.openBox<PendingBooking>('pending_bookings');
    final pendingBookings = box.values.where((b) => b.status == 'pending').toList();
    for (final pending in pendingBookings) {
      try {
        final isAvailable = await _repository.checkSlotAvailability(pending.slotId, pending.businessId, pending.locationId);
        if (!isAvailable) {
          await box.put(pending.id, PendingBooking(
            id: pending.id,
            slotId: pending.slotId,
            userId: pending.userId,
            businessId: pending.businessId,
            locationId: pending.locationId,
            createdAt: pending.createdAt,
            status: 'failed',
          ));
          _error = 'Booking conflict: Slot ${pending.slotId} is no longer available';
          notifyListeners();
          continue;
        }
        final booking = await retry(
              () => _repository.bookSlot(pending.slotId, pending.userId, pending.businessId, pending.locationId),
          maxAttempts: 3,
          delayFactor: Duration(milliseconds: 500),
        );
        _bookings.add(booking);
        await box.delete(pending.id);
        await fetchSlots(pending.businessId, pending.locationId);
        notifyListeners();
      } catch (e) {
        await box.put(pending.id, PendingBooking(
          id: pending.id,
          slotId: pending.slotId,
          userId: pending.userId,
          businessId: pending.businessId,
          locationId: pending.locationId,
          createdAt: pending.createdAt,
          status: 'failed',
        ));
        _error = 'Sync failed for booking ${pending.id}: $e';
        notifyListeners();
      }
    }
  }

  void _startConnectivityCheck() {
    _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        syncPendingBookings();
      }
    });
  }
}