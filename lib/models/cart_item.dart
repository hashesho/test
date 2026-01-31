import 'food_item.dart';

class CartItem {
  final String id;
  final FoodItem foodItem;
  final int quantity;
  final List<FoodOption> selectedOptions;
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
      selectedOptions: (json['selectedOptions'] as List<dynamic>?)
          ?.map((o) => FoodOption.fromJson(o))
          .toList() ?? [],
      specialInstructions: json['specialInstructions'] ?? '',
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'selectedOptions': selectedOptions.map((o) => o.toJson()).toList(),
      'specialInstructions': specialInstructions,
      'totalPrice': totalPrice,
    };
  }

  CartItem copyWith({
    String? id,
    FoodItem? foodItem,
    int? quantity,
    List<FoodOption>? selectedOptions,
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
    double optionsPrice = selectedOptions.fold(0.0, (sum, option) => sum + option.price);
    return (basePrice + optionsPrice) * quantity;
  }
}
