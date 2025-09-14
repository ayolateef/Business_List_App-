import 'package:flutter/foundation.dart';

import '../data/models/bookings.dart';
import '../data/models/slot.dart';
import '../data/repositories/booking_repository.dart';



class BookingProvider extends ChangeNotifier {
  final BookingRepository _repository;
  List<Slot> _availableSlots = [];
  List<Booking> _bookings = [];
  String? _selectedLocationId;
  bool _isLoading = false;
  String? _error;

  BookingProvider(this._repository);

  List<Slot> get availableSlots => _availableSlots;
  List<Booking> get bookings => _bookings;
  String? get selectedLocationId => _selectedLocationId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setLocationId(String locationId) {
    _selectedLocationId = locationId;
    notifyListeners();
  }

  Future<void> fetchSlots(String businessId, String locationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _availableSlots = await _repository.fetchSlots(businessId, locationId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookSlot(String slotId, String userId, String businessId, String locationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final booking = await _repository.bookSlot(slotId, userId, businessId, locationId);
      _bookings.add(booking);
      _availableSlots = _availableSlots.map((slot) {
        if (slot.id == slotId) {
          return Slot(
            id: slot.id,
            businessId: slot.businessId,
            startTime: slot.startTime,
            endTime: slot.endTime,
            isAvailable: false,
            locationId: slot.locationId,
          );
        }
        return slot;
      }).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}