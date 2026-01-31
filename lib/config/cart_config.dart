import 'package:flutter/material.dart';

/// Centralized cart configuration
/// This file contains all cart-related parameters that can be easily
/// connected to a backend API in the future
class CartConfig {
  // Cart behavior settings
  static const bool requireAuthToAddItems = true;
  static const bool requireAuthToViewCart = true;
  static const bool showCartButtonForGuests = false;
  
  // Cart UI settings
  static const double cartButtonHeight = 56.0;
  static const double cartButtonBorderRadius = 28.0;
  static const EdgeInsets cartButtonMargin = EdgeInsets.all(16.0);
  static const EdgeInsets cartButtonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 8);
  
  // Cart calculation settings (can be replaced with backend values)
  static const double defaultDeliveryFee = 2.99;
  static const double defaultTaxRate = 0.08; // 8%
  
  // Cart message settings
  static const Duration snackBarDuration = Duration(seconds: 2);
  static const String itemAddedMessage = 'Item added to cart';
  static const String signInRequiredMessage = 'You need to sign in to add items to cart.';
  static const String signInRequiredTitle = 'Sign In Required';
  static const String signInButtonText = 'Sign In';
  static const String cancelButtonText = 'Cancel';
  
  // Cart validation settings
  static const int maxQuantityPerItem = 99;
  static const int minQuantityPerItem = 1;
  
  // Backend API endpoints (for future integration)
  static const String addToCartEndpoint = '/api/cart/add';
  static const String updateCartEndpoint = '/api/cart/update';
  static const String removeFromCartEndpoint = '/api/cart/remove';
  static const String getCartEndpoint = '/api/cart';
  static const String checkoutEndpoint = '/api/cart/checkout';
}

/// Cart item model for backend integration
class CartItemModel {
  final String id;
  final String foodItemId;
  final String name;
  final double price;
  final int quantity;
  final List<String> selectedOptions;
  final String specialInstructions;
  final double totalPrice;
  final DateTime? addedAt;

  CartItemModel({
    required this.id,
    required this.foodItemId,
    required this.name,
    required this.price,
    required this.quantity,
    this.selectedOptions = const [],
    this.specialInstructions = '',
    required this.totalPrice,
    this.addedAt,
  });

  /// Convert to JSON for backend API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodItemId': foodItemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'selectedOptions': selectedOptions,
      'specialInstructions': specialInstructions,
      'totalPrice': totalPrice,
      'addedAt': addedAt?.toIso8601String(),
    };
  }

  /// Create from JSON from backend API
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      foodItemId: json['foodItemId'],
      name: json['name'],
      price: json['price'].toDouble(),
      quantity: json['quantity'],
      selectedOptions: List<String>.from(json['selectedOptions'] ?? []),
      specialInstructions: json['specialInstructions'] ?? '',
      totalPrice: json['totalPrice'].toDouble(),
      addedAt: json['addedAt'] != null ? DateTime.parse(json['addedAt']) : null,
    );
  }

  /// Create a copy with updated values
  CartItemModel copyWith({
    String? id,
    String? foodItemId,
    String? name,
    double? price,
    int? quantity,
    List<String>? selectedOptions,
    String? specialInstructions,
    double? totalPrice,
    DateTime? addedAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      foodItemId: foodItemId ?? this.foodItemId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      totalPrice: totalPrice ?? this.totalPrice,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

/// Cart calculation utilities (can be replaced with backend calculations)
class CartCalculations {
  static double calculateSubtotal(List<CartItemModel> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  static double calculateTax(double subtotal, {double? taxRate}) {
    return subtotal * (taxRate ?? CartConfig.defaultTaxRate);
  }

  static double calculateTotal(double subtotal, {double? deliveryFee, double? taxRate}) {
    final tax = calculateTax(subtotal, taxRate: taxRate);
    final delivery = deliveryFee ?? CartConfig.defaultDeliveryFee;
    return subtotal + tax + delivery;
  }

  static int getTotalItemCount(List<CartItemModel> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}

/// Cart API service (for future backend integration)
class CartApiService {
  /// Add item to cart (backend integration)
  static Future<CartItemModel> addToCart(CartItemModel item) async {
    // TODO: Implement backend API call
    // final response = await http.post(
    //   Uri.parse(CartConfig.addToCartEndpoint),
    //   headers: {'Content-Type': 'application/json'},
    //   body: jsonEncode(item.toJson()),
    // );
    // return CartItemModel.fromJson(jsonDecode(response.body));
    
    // For now, just return the item
    return item;
  }

  /// Update cart item (backend integration)
  static Future<CartItemModel> updateCartItem(CartItemModel item) async {
    // TODO: Implement backend API call
    return item;
  }

  /// Remove item from cart (backend integration)
  static Future<void> removeFromCart(String itemId) async {
    // TODO: Implement backend API call
  }

  /// Get cart items (backend integration)
  static Future<List<CartItemModel>> getCartItems() async {
    // TODO: Implement backend API call
    return [];
  }

  /// Clear cart (backend integration)
  static Future<void> clearCart() async {
    // TODO: Implement backend API call
  }
}
