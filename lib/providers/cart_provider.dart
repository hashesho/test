import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../config/cart_config.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String? _currentRestaurantId;
  String? _currentRestaurantName;
  static const String _cartKey = 'cart_items';
  static const String _restaurantKey = 'current_restaurant';

  List<CartItem> get items => List.unmodifiable(_items);
  
  String? get currentRestaurantId => _currentRestaurantId;
  String? get currentRestaurantName => _currentRestaurantName;
  bool get hasItems => _items.isNotEmpty;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get deliveryFee => CartConfig.defaultDeliveryFee;

  double get total => subtotal + deliveryFee;

  CartProvider() {
    _loadCart();
  }

  bool canAddItemFromRestaurant(String restaurantId, String restaurantName) {
    if (_items.isEmpty) {
      return true; // Can add from any restaurant if cart is empty
    }
    return _currentRestaurantId == restaurantId;
  }

  void addItem(FoodItem foodItem, String restaurantId, String restaurantName, {int quantity = 1, List<String> selectedOptions = const [], String specialInstructions = ''}) {
    // Check if we can add items from this restaurant
    if (!canAddItemFromRestaurant(restaurantId, restaurantName)) {
      throw Exception('Cannot add items from multiple restaurants. Please clear your cart first.');
    }

    // Set current restaurant if cart is empty
    if (_items.isEmpty) {
      _currentRestaurantId = restaurantId;
      _currentRestaurantName = restaurantName;
    }

    final existingItemIndex = _items.indexWhere(
      (item) => item.foodItem.id == foodItem.id,
    );

    if (existingItemIndex != -1) {
      _items[existingItemIndex] = _items[existingItemIndex].copyWith(
        quantity: _items[existingItemIndex].quantity + quantity,
        totalPrice: (_items[existingItemIndex].quantity + quantity) * foodItem.price,
      );
    } else {
      _items.add(CartItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        foodItem: foodItem,
        quantity: quantity,
        selectedOptions: [],
        specialInstructions: specialInstructions,
        totalPrice: foodItem.price * quantity,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(String itemId, int newQuantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(
          quantity: newQuantity,
          totalPrice: _items[index].foodItem.price * newQuantity,
        );
      }
      notifyListeners();
    }
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _currentRestaurantId = null;
    _currentRestaurantName = null;
    
    // Clear from storage
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove(_cartKey);
      prefs.remove(_restaurantKey);
    });
    
    if (kDebugMode) {
      print('✅ Cleared cart for state sync');
    }
    
    notifyListeners();
  }

  CartItem? getItemById(String itemId) {
    try {
      return _items.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }

  // Cart persistence methods
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save cart items
      final cartItemsJson = _items.map((item) => item.toJson()).toList();
      await prefs.setString(_cartKey, json.encode(cartItemsJson));
      
      // Save current restaurant info
      await prefs.setString(_restaurantKey, json.encode({
        'id': _currentRestaurantId,
        'name': _currentRestaurantName,
      }));
      
      if (kDebugMode) print('Cart saved successfully');
    } catch (e) {
      if (kDebugMode) print('Error saving cart: $e');
    }
  }

  Future<void> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load cart items
      final cartItemsString = prefs.getString(_cartKey);
      if (cartItemsString != null) {
        final cartItemsJson = json.decode(cartItemsString) as List;
        _items.clear();
        
        for (final itemJson in cartItemsJson) {
          try {
            final cartItem = CartItem.fromJson(itemJson);
            _items.add(cartItem);
          } catch (e) {
            if (kDebugMode) print('Error loading cart item: $e');
          }
        }
      }
      
      // Load current restaurant info
      final restaurantString = prefs.getString(_restaurantKey);
      if (restaurantString != null) {
        final restaurantJson = json.decode(restaurantString);
        _currentRestaurantId = restaurantJson['id'];
        _currentRestaurantName = restaurantJson['name'];
      }
      
      if (kDebugMode) print('Cart loaded successfully');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading cart: $e');
      notifyListeners();
    }
  }

  // Override methods to save cart automatically
  @override
  void notifyListeners() {
    super.notifyListeners();
    _saveCart();
  }
}
