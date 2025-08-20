class FoodItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final bool isVegetarian;
  final bool isVegan;
  final bool isSpicy;
  final bool isPopular;
  final double rating;
  final int reviewCount;
  final List<String> ingredients;
  final int preparationTime; // in minutes

  FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.isVegetarian,
    required this.isVegan,
    required this.isSpicy,
    required this.isPopular,
    required this.rating,
    required this.reviewCount,
    required this.ingredients,
    required this.preparationTime,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      restaurantId: json['restaurantId'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      price: json['price'].toDouble(),
      category: json['category'],
      isVegetarian: json['isVegetarian'],
      isVegan: json['isVegan'],
      isSpicy: json['isSpicy'],
      isPopular: json['isPopular'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      ingredients: List<String>.from(json['ingredients']),
      preparationTime: json['preparationTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'isSpicy': isSpicy,
      'isPopular': isPopular,
      'rating': rating,
      'reviewCount': reviewCount,
      'ingredients': ingredients,
      'preparationTime': preparationTime,
    };
  }

  FoodItem copyWith({
    String? id,
    String? restaurantId,
    String? name,
    String? description,
    String? imageUrl,
    double? price,
    String? category,
    bool? isVegetarian,
    bool? isVegan,
    bool? isSpicy,
    bool? isPopular,
    double? rating,
    int? reviewCount,
    List<String>? ingredients,
    int? preparationTime,
  }) {
    return FoodItem(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      category: category ?? this.category,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      isVegan: isVegan ?? this.isVegan,
      isSpicy: isSpicy ?? this.isSpicy,
      isPopular: isPopular ?? this.isPopular,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      ingredients: ingredients ?? this.ingredients,
      preparationTime: preparationTime ?? this.preparationTime,
    );
  }
}
