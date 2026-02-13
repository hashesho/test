import 'food_item.dart';

class CartItem {
  final String id;
  final FoodItem foodItem;
  final int quantity;
  final Map<String, dynamic> selectedOptions;
  final String specialInstructions;
  final double totalPrice;

  CartItem({
    required this.id,
    required this.foodItem,
    required this.quantity,
    required this.selectedOptions,
    required this.specialInstructions,
    required this.totalPrice,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? '',
      foodItem: FoodItem.fromJson(json['foodItem']),
      quantity: json['quantity'] ?? 1,
      selectedOptions: Map<String, dynamic>.from(json['selectedOptions'] ?? {}),
      specialInstructions: json['specialInstructions'] ?? '',
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'selectedOptions': selectedOptions,
      'specialInstructions': specialInstructions,
      'totalPrice': totalPrice,
    };
  }

  CartItem copyWith({
    String? id,
    FoodItem? foodItem,
    int? quantity,
    Map<String, dynamic>? selectedOptions,
    String? specialInstructions,
    double? totalPrice,
  }) {
    return CartItem(
      id: id ?? this.id,
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }

  double calculateTotalPrice() {
    double basePrice = foodItem.price;
    // For now, selectedOptions is a Map, so we'll just use base price
    // In a real implementation, you'd calculate options price from the map
    return basePrice * quantity;
  }
}
