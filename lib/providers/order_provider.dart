import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as cloud_firestore;
import '../models/order.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/user_profile.dart';
import '../models/user_address.dart';
import 'firestore_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  List<Order> _userOrders = [];
  bool _isLoading = false;
  OrderStatus? _statusFilter;
  String? _restaurantIdFilter;
  DateTime? _startDate;
  DateTime? _endDate;
  String _searchQuery = '';
  cloud_firestore.DocumentSnapshot? _lastDocument;
  
  List<Order> get orders => _orders;
  List<Order> get userOrders => _userOrders;
  bool get isLoading => _isLoading;
  
  // Fetch all orders (admin)
  Future<void> fetchAllOrders({
    OrderStatus? status,
    String? restaurantId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final orders = await FirestoreService.getOrders(
        userId: null, // Get all orders for admin
        status: status,
        restaurantId: restaurantId,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
        lastDocument: _lastDocument,
      );
      
      _orders = orders;
      _lastDocument = orders.isNotEmpty 
          ? orders.last.docs.last 
          : null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching orders: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Fetch user orders
  Future<void> fetchUserOrders(String userId, {
    OrderStatus? status,
    String? restaurantId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final orders = await FirestoreService.getUserOrders(
        userId: userId,
        status: status,
        restaurantId: restaurantId,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
        lastDocument: _lastDocument,
      );
      
      _userOrders = orders;
      _lastDocument = orders.isNotEmpty 
          ? orders.last.docs.last 
          : null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching user orders: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Load more orders (pagination)
  Future<void> loadMoreOrders({bool isAdmin = false}) async {
    if (_isLoading || _lastDocument == null) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final moreOrders = await FirestoreService.getUserOrders(
        userId: isAdmin ? null : _userOrders.isNotEmpty ? _userOrders.first.userId : '',
        status: _statusFilter,
        restaurantId: _restaurantIdFilter,
        startDate: _startDate,
        endDate: _endDate,
        limit: 20,
        lastDocument: _lastDocument,
      );
      
      if (isAdmin) {
        _orders.addAll(moreOrders);
      } else {
        _userOrders.addAll(moreOrders);
      }
      
      _lastDocument = moreOrders.isNotEmpty 
          ? moreOrders.last.docs.last 
          : null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading more orders: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get order by ID
  Future<Order?> getOrder(String orderId) async {
    return FirestoreService.getOrder(orderId);
  }
  
  // Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus.toString(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      
      // Update local order in list
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        _orders[orderIndex] = _orders[orderIndex].copyWith(status: newStatus);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Error updating order status: $e');
    }
  }
  
  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': OrderStatus.cancelled.toString(),
        'cancelledAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      
      // Update local order in list
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        _orders[orderIndex] = _orders[orderIndex].copyWith(status: OrderStatus.cancelled);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Error cancelling order: $e');
    }
  }
  
  // Set filters
  void setStatusFilter(OrderStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }
  
  void setRestaurantFilter(String? restaurantId) {
    _restaurantIdFilter = restaurantId;
    notifyListeners();
  }
  
  void setDateRangeFilter(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }
  
  void clearOrders() {
    _orders.clear();
    _userOrders.clear();
    _lastDocument = null;
    notifyListeners();
  }
  
  void clearUserOrders() {
    _userOrders.clear();
    _lastDocument = null;
    notifyListeners();
  }
  
  // Search orders
  Future<void> searchOrders(String query) async {
    _searchQuery = query;
    _lastDocument = null;
    await fetchUserOrders(isAdmin: false);
  }
  
  // Real-time listeners
  Stream<List<Order>> watchAllOrders() {
    return FirestoreService.watchUserOrders(''); // Admin can watch all orders
  }
  
  Stream<List<Order>> watchUserOrders(String userId) {
    return FirestoreService.watchUserOrders(userId);
  }
  
  // Get order analytics
  Future<Map<String, dynamic>> getOrderAnalytics(String orderId) async {
    final order = await getOrder(orderId);
    if (order != null) {
      return {
        'orderId': order.id,
        'restaurantId': order.restaurantId,
        'total': order.total,
        'subtotal': order.subtotal,
        'deliveryFee': order.deliveryFee,
        'status': order.status.toString(),
        'orderDate': order.orderDate.toIso8601String(),
        'items': order.items.length,
        'customerName': order.deliveryAddress,
      };
    }
    return {};
  }
  
  Future<Map<String, dynamic>> getUserOrderAnalytics(String userId) async {
    final orders = _userOrders;
    if (orders.isEmpty) {
      return {
        'totalOrders': 0,
        'totalSpent': 0.0,
        'averageOrderValue': 0.0,
        'recentOrders': [],
      };
    }
    
    final totalOrders = orders.length;
    final totalSpent = orders.fold(0.0, (sum, order) => sum + order.total);
    final averageOrderValue = totalSpent / totalOrders;
    
    final recentOrders = orders
        .where((order) => order.status == OrderStatus.delivered)
        .take(5)
        .map((order) => {
          'orderId': order.id,
          'restaurantName': order.restaurant.name,
          'orderDate': order.orderDate.toIso8601String(),
          'total': order.total,
          'status': order.status.toString(),
          'itemsCount': order.items.length,
        })
        .toList();
    
    return {
      'totalOrders': totalOrders,
      'totalSpent': totalSpent,
      'averageOrderValue': averageOrderValue,
      'recentOrders': recentOrders,
    };
  }
}
