

import 'package:flutter/cupertino.dart';

import '../data/models/business.dart';
import '../data/repositories/business_repository.dart';

import 'package:flutter/foundation.dart';


class BusinessProvider extends ChangeNotifier {
  final BusinessRepository _repository;
  List<Business> _businesses = [];
  List<Business> _filteredBusinesses = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  bool _isSearching = false;

  BusinessProvider(this._repository) {
    fetchBusinesses();
  }

  List<Business> get businesses => _filteredBusinesses.isNotEmpty ? _filteredBusinesses : _businesses;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get error => _error;
  bool get isSearching => _isSearching;
  List<Business> get filteredBusinesses => _filteredBusinesses;

  Future<void> fetchBusinesses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      print('Fetching businesses...');
      // Add timeout to prevent indefinite loading
      _businesses = await _repository.getBusinesses().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Timed out fetching businesses');
        },
      );
      _filteredBusinesses = _businesses;
      print('Fetched ${_businesses.length} businesses');
    } catch (e) {
      _error = e.toString();
      _businesses = [];
      _filteredBusinesses = [];
      print('Error in fetchBusinesses: $e');
    }
    _isLoading = false;
    _isSearching = false;
    notifyListeners();
  }

  List<Business> searchBusinesses(String query, List<Business> businesses) {
    if (query.isEmpty) return businesses;
    return businesses.where((business) {
      return business.name.toLowerCase().contains(query.toLowerCase()) ||
          business.description.toLowerCase().contains(query.toLowerCase()) ||
          business.locations.any((location) => location.toLowerCase().contains(query.toLowerCase())) ||
          business.contactNumber.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  void search(String query) {
    _searchQuery = query;
    _isSearching = query.isNotEmpty;
    print('Searching with query: "$query", isSearching: $_isSearching');
    _filteredBusinesses = searchBusinesses(query, _businesses);
    print('Found ${_filteredBusinesses.length} results');
    notifyListeners();
  }
}