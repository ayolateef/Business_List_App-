import 'package:flutter/cupertino.dart';

import '../data/models/business.dart';
import '../data/repositories/business_repository.dart';

import 'package:flutter/foundation.dart';

class BusinessProvider extends ChangeNotifier {
  final BusinessRepository _repository;
  List<Business> _businesses = [];
  List<Business> _filteredBusinesses = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;
  String _searchQuery = '';

  BusinessProvider(this._repository) {
    fetchBusinesses();
  }

  List<Business> get businesses => _searchQuery.isEmpty ? _businesses : _filteredBusinesses;
  List<Business> get filteredBusinesses => _filteredBusinesses;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  Future<void> fetchBusinesses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _businesses = await _repository.fetchBusinesses();
      _filteredBusinesses = _businesses;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchBusinesses(String query) {
    _isSearching = true;
    _searchQuery = query;
    notifyListeners();
    _filteredBusinesses = _repository.searchBusinesses(query, _businesses);
    _isSearching = false;
    notifyListeners();
  }
}