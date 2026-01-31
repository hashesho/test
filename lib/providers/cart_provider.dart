import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../config/cart_config.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get deliveryFee => CartConfig.defaultDeliveryFee;

  double get tax => subtotal * CartConfig.defaultTaxRate;

  double get total => subtotal + deliveryFee + tax;

  void addItem(FoodItem foodItem, {int quantity = 1, List<String> selectedOptions = const [], String specialInstructions = ''}) {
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
    notifyListeners();
  }

  CartItem? getItemById(String itemId) {
    try {
      return _items.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }
}
