import 'cart_item.dart';
import 'restaurant.dart';
import 'address.dart';

enum OrderStatus {
  placed,
  confirmed,
  preparing,
  onTheWay,
  delivered,
  cancelled,
}

class Order {
  final String id;
  final String userId;
  final Restaurant restaurant;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final OrderStatus status;
  final DateTime orderTime;
  final DateTime? estimatedDeliveryTime;
  final Address deliveryAddress;
  final String? specialInstructions;
  final String? deliveryBoyName;
  final String? deliveryBoyPhone;

  Order({
    required this.id,
    required this.userId,
    required this.restaurant,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.status,
    required this.orderTime,
    this.estimatedDeliveryTime,
    required this.deliveryAddress,
    this.specialInstructions,
    this.deliveryBoyName,
    this.deliveryBoyPhone,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['userId'],
      restaurant: Restaurant.fromJson(json['restaurant']),
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      subtotal: json['subtotal'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      tax: json['tax'].toDouble(),
      total: json['total'].toDouble(),
      status: OrderStatus.values.byName(json['status']),
      orderTime: DateTime.parse(json['orderTime']),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.parse(json['estimatedDeliveryTime'])
          : null,
      deliveryAddress: Address.fromJson(json['deliveryAddress']),
      specialInstructions: json['specialInstructions'],
      deliveryBoyName: json['deliveryBoyName'],
      deliveryBoyPhone: json['deliveryBoyPhone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'restaurant': restaurant.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'total': total,
      'status': status.name,
      'orderTime': orderTime.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'deliveryAddress': deliveryAddress.toJson(),
      'specialInstructions': specialInstructions,
      'deliveryBoyName': deliveryBoyName,
      'deliveryBoyPhone': deliveryBoyPhone,
    };
  }

  Order copyWith({
    String? id,
    String? userId,
    Restaurant? restaurant,
    List<CartItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? tax,
    double? total,
    OrderStatus? status,
    DateTime? orderTime,
    DateTime? estimatedDeliveryTime,
    Address? deliveryAddress,
    String? specialInstructions,
    String? deliveryBoyName,
    String? deliveryBoyPhone,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      restaurant: restaurant ?? this.restaurant,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      orderTime: orderTime ?? this.orderTime,
      estimatedDeliveryTime: estimatedDeliveryTime ?? this.estimatedDeliveryTime,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      deliveryBoyName: deliveryBoyName ?? this.deliveryBoyName,
      deliveryBoyPhone: deliveryBoyPhone ?? this.deliveryBoyPhone,
    );
  }
}
