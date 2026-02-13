class FoodItem {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final List<String> ingredients;
  final List<String> allergens;
  final bool isAvailable;
  final bool isVegetarian;
  final bool isVegan;
  final bool isGlutenFree;
  final int preparationTime;
  final double rating;
  final int reviewCount;
  final List<FoodVariation> variations;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.ingredients,
    required this.allergens,
    required this.isAvailable,
    required this.isVegetarian,
    required this.isVegan,
    required this.isGlutenFree,
    required this.preparationTime,
    required this.rating,
    required this.reviewCount,
    required this.variations,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      category: json['category'] ?? '',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      allergens: List<String>.from(json['allergens'] ?? []),
      isAvailable: json['isAvailable'] ?? true,
      isVegetarian: json['isVegetarian'] ?? false,
      isVegan: json['isVegan'] ?? false,
      isGlutenFree: json['isGlutenFree'] ?? false,
      preparationTime: json['preparationTime'] ?? 15,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      variations: (json['variations'] as List<dynamic>?)
          ?.map((v) => FoodVariation.fromJson(v))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
      'ingredients': ingredients,
      'allergens': allergens,
      'isAvailable': isAvailable,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'isGlutenFree': isGlutenFree,
      'preparationTime': preparationTime,
      'rating': rating,
      'reviewCount': reviewCount,
      'variations': variations.map((v) => v.toJson()).toList(),
    };
  }
}

class FoodVariation {
  final String id;
  final String name;
  final double price;
  final List<FoodOption> options;

  FoodVariation({
    required this.id,
    required this.name,
    required this.price,
    required this.options,
  });

  factory FoodVariation.fromJson(Map<String, dynamic> json) {
    return FoodVariation(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      options: (json['options'] as List<dynamic>?)
          ?.map((o) => FoodOption.fromJson(o))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'options': options.map((o) => o.toJson()).toList(),
    };
  }
}

class FoodOption {
  final String id;
  final String name;
  final double price;

  FoodOption({
    required this.id,
    required this.name,
    required this.price,
  });

  factory FoodOption.fromJson(Map<String, dynamic> json) {
    return FoodOption(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }
}
