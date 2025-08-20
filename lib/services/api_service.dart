import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/address.dart';
import 'package:uuid/uuid.dart';

class ApiService {
  static const String baseUrl = 'https://api.rapido.com'; // Mock URL
  final uuid = const Uuid();

  // Mock authentication
  Future<User> signIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    // Mock authentication logic
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }
    
    return User(
      id: uuid.v4(),
      name: 'John Doe',
      email: email,
      phoneNumber: '+1234567890',
      profileImage: null,
      createdAt: DateTime.now(),
    );
  }

  Future<User> signUp(String name, String email, String password, String phoneNumber) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (name.isEmpty || email.isEmpty || password.isEmpty || phoneNumber.isEmpty) {
      throw Exception('All fields are required');
    }
    
    return User(
      id: uuid.v4(),
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      profileImage: null,
      createdAt: DateTime.now(),
    );
  }

  Future<User> updateProfile(String userId, {String? name, String? phoneNumber, String? profileImage}) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return User(
      id: userId,
      name: name ?? 'John Doe',
      email: 'john@example.com',
      phoneNumber: phoneNumber ?? '+1234567890',
      profileImage: profileImage,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );
  }

  // Mock restaurant data
  Future<List<Restaurant>> getRestaurants() async {
    await Future.delayed(const Duration(seconds: 1));
    
    return _generateMockRestaurants();
  }

  Future<List<FoodItem>> getRestaurantMenu(String restaurantId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return _generateMockMenuItems(restaurantId);
  }

  // Mock order operations
  Future<Order> placeOrder({
    required String userId,
    required Restaurant restaurant,
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double tax,
    required double total,
    required Address deliveryAddress,
    String? specialInstructions,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    
    return Order(
      id: uuid.v4(),
      userId: userId,
      restaurant: restaurant,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: total,
      status: OrderStatus.placed,
      orderTime: DateTime.now(),
      estimatedDeliveryTime: DateTime.now().add(Duration(minutes: restaurant.deliveryTime)),
      deliveryAddress: deliveryAddress,
      specialInstructions: specialInstructions,
    );
  }

  Future<List<Order>> getUserOrders(String userId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return _generateMockOrders(userId);
  }

  Future<Order> getOrderDetails(String orderId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // In real app, fetch from API
    return _generateMockOrders('user123').first;
  }

  Future<bool> cancelOrder(String orderId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return true; // Mock success
  }

  Future<Order> reorderOrder(String orderId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock reorder - create new order based on existing one
    final existingOrder = _generateMockOrders('user123').first;
    return existingOrder.copyWith(
      id: uuid.v4(),
      orderTime: DateTime.now(),
      status: OrderStatus.placed,
      estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 30)),
    );
  }

  // Generate mock data
  List<Restaurant> _generateMockRestaurants() {
    final cuisines = ['Italian', 'Chinese', 'Indian', 'Mexican', 'Thai', 'American', 'Japanese', 'Mediterranean'];
    final restaurantNames = [
      'Pizza Palace', 'Dragon House', 'Spice Garden', 'Taco Fiesta', 'Thai Delight',
      'Burger Barn', 'Sushi Master', 'Olive Branch', 'Noodle Express', 'Curry Kingdom'
    ];

    return List.generate(20, (index) {
      final random = Random(index);
      return Restaurant(
        id: 'restaurant_$index',
        name: restaurantNames[index % restaurantNames.length],
        description: 'Delicious ${cuisines[index % cuisines.length]} cuisine with authentic flavors',
        imageUrl: 'https://picsum.photos/400/200?random=$index',
        rating: 3.5 + random.nextDouble() * 1.5,
        reviewCount: 50 + random.nextInt(500),
        cuisine: cuisines[index % cuisines.length],
        deliveryTime: 20 + random.nextInt(40),
        deliveryFee: 30 + random.nextDouble() * 50,
        isOpen: random.nextBool() || index < 5, // Ensure first 5 are open
        address: '${123 + index} Food Street, City',
        latitude: 12.9716 + random.nextDouble() * 0.1,
        longitude: 77.5946 + random.nextDouble() * 0.1,
        tags: _generateRandomTags(cuisines[index % cuisines.length]),
      );
    });
  }

  List<String> _generateRandomTags(String cuisine) {
    final allTags = {
      'Italian': ['Pizza', 'Pasta', 'Authentic', 'Wood Fired'],
      'Chinese': ['Dim Sum', 'Noodles', 'Szechuan', 'Cantonese'],
      'Indian': ['Spicy', 'Vegetarian', 'North Indian', 'South Indian'],
      'Mexican': ['Tacos', 'Burritos', 'Spicy', 'Authentic'],
      'Thai': ['Spicy', 'Coconut', 'Pad Thai', 'Tom Yum'],
      'American': ['Burgers', 'BBQ', 'Fast Food', 'Comfort Food'],
      'Japanese': ['Sushi', 'Ramen', 'Tempura', 'Fresh'],
      'Mediterranean': ['Healthy', 'Hummus', 'Kebabs', 'Fresh']
    };
    
    return allTags[cuisine] ?? ['Delicious', 'Popular'];
  }

  List<FoodItem> _generateMockMenuItems(String restaurantId) {
    final random = Random();
    final categories = ['Appetizers', 'Main Course', 'Desserts', 'Beverages'];
    
    final menuItems = <FoodItem>[];
    
    for (int i = 0; i < 20; i++) {
      menuItems.add(FoodItem(
        id: 'food_${restaurantId}_$i',
        restaurantId: restaurantId,
        name: _getFoodName(i),
        description: _getFoodDescription(i),
        imageUrl: 'https://picsum.photos/300/200?random=${restaurantId}_$i',
        price: 100 + random.nextDouble() * 400,
        category: categories[i % categories.length],
        isVegetarian: random.nextBool(),
        isVegan: random.nextBool(),
        isSpicy: random.nextBool(),
        isPopular: i < 5, // First 5 items are popular
        rating: 3.5 + random.nextDouble() * 1.5,
        reviewCount: 10 + random.nextInt(100),
        ingredients: _getIngredients(i),
        preparationTime: 10 + random.nextInt(20),
      ));
    }
    
    return menuItems;
  }

  String _getFoodName(int index) {
    final names = [
      'Margherita Pizza', 'Chicken Biriyani', 'Pad Thai', 'Caesar Salad', 'Fish & Chips',
      'Butter Chicken', 'Sushi Platter', 'Tacos Al Pastor', 'Ramen Bowl', 'Tiramisu',
      'Spring Rolls', 'Grilled Salmon', 'Pasta Carbonara', 'Tom Yum Soup', 'Cheesecake',
      'Fried Rice', 'Hummus Platter', 'Chicken Wings', 'Green Curry', 'Ice Cream'
    ];
    return names[index % names.length];
  }

  String _getFoodDescription(int index) {
    final descriptions = [
      'Classic Italian pizza with fresh mozzarella and basil',
      'Aromatic basmati rice with tender chicken and spices',
      'Traditional Thai stir-fried noodles with tamarind sauce',
      'Crisp romaine lettuce with parmesan and croutons',
      'Beer-battered cod with crispy fries and mushy peas',
    ];
    return descriptions[index % descriptions.length];
  }

  List<String> _getIngredients(int index) {
    final ingredientsList = [
      ['Tomato', 'Mozzarella', 'Basil', 'Flour'],
      ['Chicken', 'Basmati Rice', 'Spices', 'Onions'],
      ['Rice Noodles', 'Tofu', 'Bean Sprouts', 'Lime'],
      ['Romaine Lettuce', 'Parmesan', 'Croutons', 'Caesar Dressing'],
      ['Cod Fish', 'Potatoes', 'Flour', 'Beer Batter'],
    ];
    return ingredientsList[index % ingredientsList.length];
  }

  List<Order> _generateMockOrders(String userId) {
    final random = Random();
    final orders = <Order>[];
    
    for (int i = 0; i < 10; i++) {
      final restaurant = _generateMockRestaurants().first;
      final items = [
        CartItem(
          id: uuid.v4(),
          foodItem: _generateMockMenuItems(restaurant.id).first,
          quantity: 1 + random.nextInt(3),
          itemTotal: 250.0,
        ),
      ];
      
      orders.add(Order(
        id: 'order_$i',
        userId: userId,
        restaurant: restaurant,
        items: items,
        subtotal: 250.0,
        deliveryFee: 50.0,
        tax: 20.0,
        total: 320.0,
        status: OrderStatus.values[i % OrderStatus.values.length],
        orderTime: DateTime.now().subtract(Duration(days: i)),
        estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 30)),
        deliveryAddress: Address(
          id: uuid.v4(),
          userId: userId,
          title: 'Home',
          fullAddress: '123 Main Street, City',
          landmark: 'Near Park',
          latitude: 12.9716,
          longitude: 77.5946,
          type: AddressType.home,
          isDefault: true,
        ),
        deliveryBoyName: 'Delivery Partner ${i + 1}',
        deliveryBoyPhone: '+91987654321$i',
      ));
    }
    
    return orders;
  }
}
