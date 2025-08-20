import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../services/api_service.dart';

class RestaurantsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Restaurant> _restaurants = [];
  List<FoodItem> _menuItems = [];
  bool _isLoading = false;
  String? _error;
  
  // Filters
  String _searchQuery = '';
  String _selectedCuisine = '';
  double _maxDeliveryFee = double.infinity;
  bool _openOnly = false;
  String _sortBy = 'rating'; // rating, delivery_time, delivery_fee
  
  // Getters
  List<Restaurant> get restaurants => _restaurants;
  List<FoodItem> get menuItems => _menuItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCuisine => _selectedCuisine;
  double get maxDeliveryFee => _maxDeliveryFee;
  bool get openOnly => _openOnly;
  String get sortBy => _sortBy;

  // Filtered restaurants
  List<Restaurant> get filteredRestaurants {
    var filtered = _restaurants.where((restaurant) {
      bool matchesSearch = _searchQuery.isEmpty ||
          restaurant.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          restaurant.cuisine.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          restaurant.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));

      bool matchesCuisine = _selectedCuisine.isEmpty ||
          restaurant.cuisine == _selectedCuisine;

      bool matchesDeliveryFee = restaurant.deliveryFee <= _maxDeliveryFee;

      bool matchesOpenStatus = !_openOnly || restaurant.isOpen;

      return matchesSearch && matchesCuisine && matchesDeliveryFee && matchesOpenStatus;
    }).toList();

    // Sort restaurants
    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'delivery_time':
        filtered.sort((a, b) => a.deliveryTime.compareTo(b.deliveryTime));
        break;
      case 'delivery_fee':
        filtered.sort((a, b) => a.deliveryFee.compareTo(b.deliveryFee));
        break;
    }

    return filtered;
  }

  // Available cuisines
  List<String> get availableCuisines {
    return _restaurants.map((r) => r.cuisine).toSet().toList()..sort();
  }

  Future<void> fetchRestaurants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _restaurants = await _apiService.getRestaurants();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRestaurantMenu(String restaurantId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _menuItems = await _apiService.getRestaurantMenu(restaurantId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Restaurant? getRestaurantById(String id) {
    try {
      return _restaurants.firstWhere((restaurant) => restaurant.id == id);
    } catch (e) {
      return null;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCuisineFilter(String cuisine) {
    _selectedCuisine = cuisine;
    notifyListeners();
  }

  void setMaxDeliveryFee(double maxFee) {
    _maxDeliveryFee = maxFee;
    notifyListeners();
  }

  void setOpenOnlyFilter(bool openOnly) {
    _openOnly = openOnly;
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCuisine = '';
    _maxDeliveryFee = double.infinity;
    _openOnly = false;
    _sortBy = 'rating';
    notifyListeners();
  }

  List<Restaurant> searchRestaurants(String query) {
    if (query.isEmpty) return _restaurants;
    
    return _restaurants.where((restaurant) =>
        restaurant.name.toLowerCase().contains(query.toLowerCase()) ||
        restaurant.cuisine.toLowerCase().contains(query.toLowerCase()) ||
        restaurant.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()))
    ).toList();
  }

  List<Restaurant> getRestaurantsByCuisine(String cuisine) {
    return _restaurants.where((restaurant) => restaurant.cuisine == cuisine).toList();
  }

  List<Restaurant> getNearbyRestaurants(double userLat, double userLng, {double radiusKm = 10}) {
    return _restaurants.where((restaurant) {
      double distance = _calculateDistance(userLat, userLng, restaurant.latitude, restaurant.longitude);
      return distance <= radiusKm;
    }).toList();
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Simple distance calculation (in real app, use proper geo distance calculation)
    double deltaLat = lat2 - lat1;
    double deltaLng = lng2 - lng1;
    return (deltaLat * deltaLat + deltaLng * deltaLng) * 111; // Rough km conversion
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
