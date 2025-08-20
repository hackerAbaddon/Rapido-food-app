import 'food_item.dart';

class CartItem {
  final String id;
  final FoodItem foodItem;
  int quantity;
  final String? specialInstructions;
  final double itemTotal;

  CartItem({
    required this.id,
    required this.foodItem,
    required this.quantity,
    this.specialInstructions,
    required this.itemTotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      foodItem: FoodItem.fromJson(json['foodItem']),
      quantity: json['quantity'],
      specialInstructions: json['specialInstructions'],
      itemTotal: json['itemTotal'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'specialInstructions': specialInstructions,
      'itemTotal': itemTotal,
    };
  }

  CartItem copyWith({
    String? id,
    FoodItem? foodItem,
    int? quantity,
    String? specialInstructions,
    double? itemTotal,
  }) {
    return CartItem(
      id: id ?? this.id,
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      itemTotal: itemTotal ?? this.itemTotal,
    );
  }

  double get totalPrice => foodItem.price * quantity;
}
