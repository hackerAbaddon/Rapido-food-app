import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/restaurant.dart';
import 'package:uuid/uuid.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  Restaurant? _currentRestaurant;

  List<CartItem> get items => List.unmodifiable(_items);
  Restaurant? get currentRestaurant => _currentRestaurant;
  
  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);
  
  double get subtotal => _items.fold(0, (total, item) => total + item.totalPrice);
  
  double get deliveryFee => _currentRestaurant?.deliveryFee ?? 0.0;
  
  double get tax => subtotal * 0.08; // 8% tax
  
  double get total => subtotal + deliveryFee + tax;
  
  bool get isEmpty => _items.isEmpty;
  
  bool get isNotEmpty => _items.isNotEmpty;

  void addItem(FoodItem foodItem, {int quantity = 1, String? specialInstructions, Restaurant? restaurant}) {
    // Check if adding from different restaurant
    if (_currentRestaurant != null && _currentRestaurant!.id != foodItem.restaurantId) {
      throw Exception('Cannot add items from different restaurants');
    }

    final existingIndex = _items.indexWhere((item) => 
        item.foodItem.id == foodItem.id && 
        item.specialInstructions == specialInstructions);

    if (existingIndex != -1) {
      // Update existing item quantity
      _items[existingIndex].quantity += quantity;
    } else {
      // Add new item
      final cartItem = CartItem(
        id: const Uuid().v4(),
        foodItem: foodItem,
        quantity: quantity,
        specialInstructions: specialInstructions,
        itemTotal: foodItem.price * quantity,
      );
      _items.add(cartItem);
    }

    // Set current restaurant if first item and restaurant provided
    if (_currentRestaurant == null && restaurant != null) {
      _currentRestaurant = restaurant;
    }

    notifyListeners();
  }

  void removeItem(String cartItemId) {
    _items.removeWhere((item) => item.id == cartItemId);
    
    if (_items.isEmpty) {
      _currentRestaurant = null;
    }
    
    notifyListeners();
  }

  void updateItemQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(cartItemId);
      return;
    }

    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index != -1) {
      _items[index].quantity = newQuantity;
      notifyListeners();
    }
  }

  void incrementItem(String cartItemId) {
    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index != -1) {
      _items[index].quantity += 1;
      notifyListeners();
    }
  }

  void decrementItem(String cartItemId) {
    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity -= 1;
        notifyListeners();
      } else {
        removeItem(cartItemId);
      }
    }
  }

  void clearCart() {
    _items.clear();
    _currentRestaurant = null;
    notifyListeners();
  }

  void clearRestaurantAndReplace(FoodItem foodItem, {int quantity = 1, String? specialInstructions}) {
    clearCart();
    addItem(foodItem, quantity: quantity, specialInstructions: specialInstructions);
  }

  CartItem? getItemById(String cartItemId) {
    try {
      return _items.firstWhere((item) => item.id == cartItemId);
    } catch (e) {
      return null;
    }
  }

  int getItemQuantity(String foodItemId) {
    final item = _items.where((item) => item.foodItem.id == foodItemId);
    return item.isNotEmpty ? item.first.quantity : 0;
  }

  bool hasItemFromRestaurant(String restaurantId) {
    return _items.any((item) => item.foodItem.restaurantId == restaurantId);
  }

  bool canAddItemFromRestaurant(String restaurantId) {
    return _items.isEmpty || hasItemFromRestaurant(restaurantId);
  }
}
