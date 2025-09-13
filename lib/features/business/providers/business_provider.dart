import 'package:flutter/cupertino.dart';

import '../data/models/business.dart';
import '../data/repositories/business_repository.dart';

import 'package:flutter/foundation.dart';

import '../../../../core/utils/hive_init.dart';

class BusinessProvider with ChangeNotifier {
  List<Business> _businesses = [];
  List<Business> _filteredBusinesses = [];
  bool _isLoading = false;
  String? _error;

  List<Business> get businesses => _filteredBusinesses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final BusinessRepository _repository = BusinessRepository();

  BusinessProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await initHive();
    await _repository.initHive();
    fetchBusinesses();
  }

  Future<void> fetchBusinesses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _businesses = await _repository.fetchBusinesses();
      _filteredBusinesses = _businesses;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void search(String query) {
    _filteredBusinesses = _repository.searchBusinesses(query, _businesses);
    notifyListeners();
  }
}