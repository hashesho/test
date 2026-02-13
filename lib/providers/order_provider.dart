import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Get orders for a specific user
  List<Order> getUserOrders(String userId) {
    return _orders.where((order) => order.userId == userId).toList();
  }
  
  // Get active orders (not delivered or cancelled)
  List<Order> getActiveOrders(String userId) {
    return _orders.where((order) => 
      order.userId == userId && 
      order.status != OrderStatus.delivered && 
      order.status != OrderStatus.cancelled
    ).toList();
  }
  
  // Get completed orders
  List<Order> getCompletedOrders(String userId) {
    return _orders.where((order) => 
      order.userId == userId && 
      order.status == OrderStatus.delivered
    ).toList();
  }
  
  // Load all orders from local storage
  Future<void> loadOrders() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = prefs.getString('orders');
      
      if (ordersJson != null) {
        final List<dynamic> ordersData = json.decode(ordersJson);
        _orders = ordersData.map((orderData) => _orderFromJson(orderData)).toList();
      }
      
    } catch (e) {
      _error = 'Failed to load orders: ${e.toString()}';
      if (kDebugMode) print('Error loading orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Save a new order
  Future<void> saveOrder(Order order) async {
    try {
      _error = null;
      
      // Add to local list
      _orders.insert(0, order); // Insert at beginning (most recent first)
      
      // Save to local storage
      await _saveOrdersToStorage();
      
      if (kDebugMode) print('Order saved successfully: ${order.id}');
      
    } catch (e) {
      _error = 'Failed to save order: ${e.toString()}';
      if (kDebugMode) print('Error saving order: $e');
    }
    
    notifyListeners();
  }
  
  // Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      _error = null;
      
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        // Create updated order with new status
        final updatedOrder = Order(
          id: _orders[orderIndex].id,
          userId: _orders[orderIndex].userId,
          restaurant: _orders[orderIndex].restaurant,
          items: _orders[orderIndex].items,
          subtotal: _orders[orderIndex].subtotal,
          deliveryFee: _orders[orderIndex].deliveryFee,
          total: _orders[orderIndex].total,
          deliveryAddress: _orders[orderIndex].deliveryAddress,
          status: newStatus,
          orderDate: _orders[orderIndex].orderDate,
          estimatedDeliveryTime: _orders[orderIndex].estimatedDeliveryTime,
          deliveredAt: newStatus == OrderStatus.delivered ? DateTime.now() : _orders[orderIndex].deliveredAt,
          trackingId: _orders[orderIndex].trackingId,
          deliveryPersonName: _orders[orderIndex].deliveryPersonName,
          deliveryPersonPhone: _orders[orderIndex].deliveryPersonPhone,
          paymentMethod: _orders[orderIndex].paymentMethod,
          specialInstructions: _orders[orderIndex].specialInstructions,
        );
        
        _orders[orderIndex] = updatedOrder;
        await _saveOrdersToStorage();
        
        if (kDebugMode) print('Order status updated: $orderId -> $newStatus');
      }
      
    } catch (e) {
      _error = 'Failed to update order status: ${e.toString()}';
      if (kDebugMode) print('Error updating order status: $e');
    }
    
    notifyListeners();
  }
  
  // Cancel an order
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.cancelled);
  }
  
  // Delete an order (for admin or user cleanup)
  Future<void> deleteOrder(String orderId) async {
    try {
      _error = null;
      
      _orders.removeWhere((order) => order.id == orderId);
      await _saveOrdersToStorage();
      
      if (kDebugMode) print('Order deleted: $orderId');
      
    } catch (e) {
      _error = 'Failed to delete order: ${e.toString()}';
      if (kDebugMode) print('Error deleting order: $e');
    }
    
    notifyListeners();
  }
  
  // Clear all orders (for testing or logout)
  Future<void> clearOrders() async {
    try {
      _orders.clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('orders');
      
      if (kDebugMode) print('All orders cleared');
      
    } catch (e) {
      _error = 'Failed to clear orders: ${e.toString()}';
      if (kDebugMode) print('Error clearing orders: $e');
    }
    
    notifyListeners();
  }
  
  // Get order by ID
  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }
  
  // Get order statistics for a user
  Map<String, int> getUserOrderStats(String userId) {
    final userOrders = getUserOrders(userId);
    
    return {
      'total': userOrders.length,
      'completed': userOrders.where((o) => o.status == OrderStatus.delivered).length,
      'cancelled': userOrders.where((o) => o.status == OrderStatus.cancelled).length,
      'active': userOrders.where((o) => 
        o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled
      ).length,
    };
  }
  
  // Save orders to local storage
  Future<void> _saveOrdersToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = json.encode(_orders.map((order) => _orderToJson(order)).toList());
      await prefs.setString('orders', ordersJson);
    } catch (e) {
      if (kDebugMode) print('Error saving orders to storage: $e');
      rethrow;
    }
  }
  
  // Convert Order to JSON for storage
  Map<String, dynamic> _orderToJson(Order order) {
    return {
      'id': order.id,
      'userId': order.userId,
      'restaurant': {
        'id': order.restaurant.id,
        'name': order.restaurant.name,
        'description': order.restaurant.description,
        'imageUrl': order.restaurant.imageUrl,
        'coverImage': order.restaurant.coverImage,
        'rating': order.restaurant.rating,
        'deliveryTime': order.restaurant.deliveryTime,
        'deliveryFee': order.restaurant.deliveryFee,
        'cuisine': order.restaurant.cuisine,
        'address': order.restaurant.address,
        'isOpen': order.restaurant.isOpen,
        'categories': order.restaurant.categories,
        'facebookUrl': order.restaurant.facebookUrl,
        'instagramUrl': order.restaurant.instagramUrl,
        'phone': order.restaurant.phone,
        'latitude': order.restaurant.latitude,
        'longitude': order.restaurant.longitude,
      },
      'items': order.items.map((item) => {
        'foodItem': {
          'id': item.foodItem.id,
          'name': item.foodItem.name,
          'description': item.foodItem.description,
          'imageUrl': item.foodItem.imageUrl,
          'price': item.foodItem.price,
          'category': item.foodItem.category,
          'ingredients': item.foodItem.ingredients,
          'allergens': item.foodItem.allergens,
          'isAvailable': item.foodItem.isAvailable,
          'isVegetarian': item.foodItem.isVegetarian,
          'isVegan': item.foodItem.isVegan,
          'isGlutenFree': item.foodItem.isGlutenFree,
          'preparationTime': item.foodItem.preparationTime,
          'rating': item.foodItem.rating,
          'reviewCount': item.foodItem.reviewCount,
          'variations': item.foodItem.variations,
        },
        'quantity': item.quantity,
        'selectedOptions': item.selectedOptions,
        'specialInstructions': item.specialInstructions,
        'totalPrice': item.totalPrice,
      }).toList(),
      'subtotal': order.subtotal,
      'deliveryFee': order.deliveryFee,
      'total': order.total,
      'deliveryAddress': order.deliveryAddress,
      'status': order.status.toString().split('.').last,
      'orderDate': order.orderDate.toIso8601String(),
      'estimatedDeliveryTime': order.estimatedDeliveryTime?.toIso8601String(),
      'deliveredAt': order.deliveredAt?.toIso8601String(),
      'trackingId': order.trackingId,
      'deliveryPersonName': order.deliveryPersonName,
      'deliveryPersonPhone': order.deliveryPersonPhone,
      'paymentMethod': order.paymentMethod,
      'specialInstructions': order.specialInstructions,
    };
  }
  
  // Convert JSON from storage to Order
  Order _orderFromJson(Map<String, dynamic> json) {
    // Parse restaurant
    final restaurantData = json['restaurant'] as Map<String, dynamic>;
    final restaurant = Restaurant(
      id: restaurantData['id'],
      name: restaurantData['name'],
      description: restaurantData['description'],
      imageUrl: restaurantData['imageUrl'],
      coverImage: restaurantData['coverImage'],
      rating: restaurantData['rating'].toDouble(),
      deliveryTime: restaurantData['deliveryTime'],
      deliveryFee: restaurantData['deliveryFee'].toDouble(),
      cuisine: restaurantData['cuisine'],
      address: restaurantData['address'],
      isOpen: restaurantData['isOpen'],
      categories: List<String>.from(restaurantData['categories']),
      facebookUrl: restaurantData['facebookUrl'],
      instagramUrl: restaurantData['instagramUrl'],
      phone: restaurantData['phone'],
      latitude: restaurantData['latitude'],
      longitude: restaurantData['longitude'],
    );
    
    // Parse cart items
    final itemsData = json['items'] as List;
    final items = itemsData.map((itemData) {
      final itemMap = itemData as Map<String, dynamic>;
      final foodItemData = itemMap['foodItem'] as Map<String, dynamic>;
      
      final foodItem = FoodItem(
        id: foodItemData['id'],
        name: foodItemData['name'],
        description: foodItemData['description'],
        imageUrl: foodItemData['imageUrl'],
        price: foodItemData['price'].toDouble(),
        category: foodItemData['category'],
        ingredients: List<String>.from(foodItemData['ingredients']),
        allergens: List<String>.from(foodItemData['allergens']),
        isAvailable: foodItemData['isAvailable'],
        isVegetarian: foodItemData['isVegetarian'],
        isVegan: foodItemData['isVegan'],
        isGlutenFree: foodItemData['isGlutenFree'],
        preparationTime: foodItemData['preparationTime'],
        rating: foodItemData['rating'].toDouble(),
        reviewCount: foodItemData['reviewCount'],
        variations: (foodItemData['variations'] as List?)?.map((v) => FoodVariation.fromJson(v)).toList() ?? [],
      );
      
      return CartItem(
        id: itemMap['id'] ?? '',
        foodItem: foodItem,
        quantity: itemMap['quantity'],
        selectedOptions: Map<String, dynamic>.from(itemMap['selectedOptions'] ?? {}),
        specialInstructions: itemMap['specialInstructions'] ?? '',
        totalPrice: itemMap['totalPrice'].toDouble(),
      );
    }).toList();
    
    // Parse order status
    final statusString = json['status'] as String;
    final status = OrderStatus.values.firstWhere(
      (status) => status.toString().split('.').last == statusString,
      orElse: () => OrderStatus.pending,
    );
    
    return Order(
      id: json['id'],
      userId: json['userId'],
      restaurant: restaurant,
      items: items,
      subtotal: json['subtotal'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      total: json['total'].toDouble(),
      deliveryAddress: json['deliveryAddress'],
      status: status,
      orderDate: DateTime.parse(json['orderDate']),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null 
        ? DateTime.parse(json['estimatedDeliveryTime']) 
        : null,
      deliveredAt: json['deliveredAt'] != null 
        ? DateTime.parse(json['deliveredAt']) 
        : null,
      trackingId: json['trackingId'],
      deliveryPersonName: json['deliveryPersonName'],
      deliveryPersonPhone: json['deliveryPersonPhone'],
      paymentMethod: json['paymentMethod'],
      specialInstructions: json['specialInstructions'] ?? '',
    );
  }
}
