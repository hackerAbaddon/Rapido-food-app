import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/restaurant.dart';
import '../models/address.dart';
import '../services/api_service.dart';

class OrdersProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Order> _orders = [];
  Order? _currentOrder;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Order> get orders => List.unmodifiable(_orders);
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Active orders (not delivered or cancelled)
  List<Order> get activeOrders {
    return _orders.where((order) => 
        order.status != OrderStatus.delivered && 
        order.status != OrderStatus.cancelled
    ).toList();
  }

  // Order history (delivered or cancelled)
  List<Order> get orderHistory {
    return _orders.where((order) => 
        order.status == OrderStatus.delivered || 
        order.status == OrderStatus.cancelled
    ).toList();
  }

  Future<void> fetchOrders(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _apiService.getUserOrders(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> placeOrder({
    required String userId,
    required Restaurant restaurant,
    required List<CartItem> items,
    required Address deliveryAddress,
    String? specialInstructions,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
      final deliveryFee = restaurant.deliveryFee;
      final tax = subtotal * 0.08; // 8% tax
      final total = subtotal + deliveryFee + tax;

      final order = await _apiService.placeOrder(
        userId: userId,
        restaurant: restaurant,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        tax: tax,
        total: total,
        deliveryAddress: deliveryAddress,
        specialInstructions: specialInstructions,
      );

      _orders.insert(0, order); // Add to beginning of list
      _currentOrder = order;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {

      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> trackOrder(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _apiService.getOrderDetails(orderId);
      _currentOrder = order;
      
      // Update order in the list
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = order;
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _apiService.cancelOrder(orderId);
      if (success) {
        // Update order status in local list
        final index = _orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: OrderStatus.cancelled);
        }
        
        // Update current order if it's the one being cancelled
        if (_currentOrder?.id == orderId) {
          _currentOrder = _currentOrder!.copyWith(status: OrderStatus.cancelled);
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> reorderOrder(Order order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newOrder = await _apiService.reorderOrder(order.id);
      _orders.insert(0, newOrder);
      _currentOrder = newOrder;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  void setCurrentOrder(Order? order) {
    _currentOrder = order;
    notifyListeners();
  }

  void clearCurrentOrder() {
    _currentOrder = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get orders by status
  List<Order> getOrdersByStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Calculate total spent by user
  double getTotalSpent() {
    return _orders
        .where((order) => order.status == OrderStatus.delivered)
        .fold(0.0, (sum, order) => sum + order.total);
  }

  // Get favorite restaurants based on order frequency
  List<Restaurant> getFavoriteRestaurants() {
    final restaurantCounts = <String, int>{};
    final restaurantObjects = <String, Restaurant>{};

    for (final order in _orders.where((o) => o.status == OrderStatus.delivered)) {
      final restaurantId = order.restaurant.id;
      restaurantCounts[restaurantId] = (restaurantCounts[restaurantId] ?? 0) + 1;
      restaurantObjects[restaurantId] = order.restaurant;
    }

    final sortedEntries = restaurantCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedEntries
        .map((entry) => restaurantObjects[entry.key]!)
        .take(5) // Top 5 favorites
        .toList();
  }

  // Simulate real-time order updates (in real app, this would use WebSocket or similar)
  void simulateOrderStatusUpdate(String orderId, OrderStatus newStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: newStatus);
      
      if (_currentOrder?.id == orderId) {
        _currentOrder = _currentOrder!.copyWith(status: newStatus);
      }
      
      notifyListeners();
    }
  }
}
