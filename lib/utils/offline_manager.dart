import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/restaurant.dart';
import '../providers/cart_provider.dart';
import '../models/order.dart';
import '../services/firebase_service.dart';

/// Offline support manager for caching data and syncing when online
class OfflineManager {
  static const String _restaurantsCacheKey = 'cached_restaurants';
  static const String _cartCacheKey = 'cached_cart';
  static const String _pendingOrdersKey = 'pending_orders';
  static const String _lastSyncKey = 'last_sync_time';

  static final OfflineManager _instance = OfflineManager._internal();
  factory OfflineManager() => _instance;
  OfflineManager._internal();

  final Connectivity _connectivity = Connectivity();
  late SharedPreferences _prefs;

  /// Initialize offline manager
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.isNotEmpty) {
        _onConnectivityChanged(results.first);
      }
    });

    if (kDebugMode) {
      print('✅ Offline manager initialized');
    }
  }

  /// Check if device is online
  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Cache restaurants locally
  Future<void> cacheRestaurants(List<Restaurant> restaurants) async {
    try {
      final restaurantsJson = restaurants.map((r) => r.toJson()).toList();
      final data = json.encode(restaurantsJson);
      await _prefs.setString(_restaurantsCacheKey, data);

      if (kDebugMode) {
        print('✅ Cached ${restaurants.length} restaurants locally');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to cache restaurants: $e');
      }
    }
  }

  /// Get cached restaurants
  Future<List<Restaurant>> getCachedRestaurants() async {
    try {
      final data = _prefs.getString(_restaurantsCacheKey);
      if (data == null) return [];

      final restaurantsJson = json.decode(data) as List;
      final restaurants = restaurantsJson
          .map((json) => Restaurant.fromJson(json))
          .toList();

      if (kDebugMode) {
        print('✅ Loaded ${restaurants.length} cached restaurants');
      }

      return restaurants;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to load cached restaurants: $e');
      }
      return [];
    }
  }

  /// Cache cart locally
  Future<void> cacheCart(CartProvider cartProvider) async {
    try {
      final cartData = {
        'items': cartProvider.items.map((item) => item.toJson()).toList(),
        'currentRestaurantId': cartProvider.currentRestaurantId,
        'currentRestaurantName': cartProvider.currentRestaurantName,
        'subtotal': cartProvider.subtotal,
        'deliveryFee': cartProvider.deliveryFee,
        'total': cartProvider.total,
        'itemCount': cartProvider.itemCount,
      };

      final data = json.encode(cartData);
      await _prefs.setString(_cartCacheKey, data);

      if (kDebugMode) {
        print('✅ Cached cart with ${cartProvider.itemCount} items');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to cache cart: $e');
      }
    }
  }

  /// Get cached cart
  Future<Map<String, dynamic>?> getCachedCart() async {
    try {
      final data = _prefs.getString(_cartCacheKey);
      if (data == null) return null;

      final cartJson = json.decode(data) as Map<String, dynamic>;

      if (kDebugMode) {
        print('✅ Loaded cached cart with ${cartJson['itemCount'] ?? 0} items');
      }

      return cartJson;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to load cached cart: $e');
      }
      return null;
    }
  }

  /// Add pending order for sync
  Future<void> addPendingOrder(Order order) async {
    try {
      final pendingOrders = await _getPendingOrders();
      pendingOrders.add(order);

      final ordersJson = pendingOrders.map((o) => o.toJson()).toList();
      final data = json.encode(ordersJson);
      await _prefs.setString(_pendingOrdersKey, data);

      if (kDebugMode) {
        print('✅ Added pending order: ${order.id}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to add pending order: $e');
      }
    }
  }

  /// Get pending orders
  Future<List<Order>> getPendingOrders() async {
    return await _getPendingOrders();
  }

  Future<List<Order>> _getPendingOrders() async {
    try {
      final data = _prefs.getString(_pendingOrdersKey);
      if (data == null) return [];

      final ordersJson = json.decode(data) as List;
      final orders = ordersJson
          .map((json) => Order.fromJson(json))
          .toList();

      return orders;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to load pending orders: $e');
      }
      return [];
    }
  }

  /// Sync pending orders when online
  Future<void> syncPendingOrders() async {
    if (!await isOnline()) return;

    try {
      final pendingOrders = await getPendingOrders();
      if (pendingOrders.isEmpty) return;

      for (final order in pendingOrders) {
        try {
          // Attempt to sync order to Firebase
          await FirebaseService.setData('orders/${order.id}', order.toJson());
          if (kDebugMode) {
            print('✅ Synced order: ${order.id}');
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Failed to sync order ${order.id}: $e');
          }
          // Keep order in pending list if sync fails
          continue;
        }
      }

      // Clear successfully synced orders
      await _prefs.remove(_pendingOrdersKey);
      await _updateLastSyncTime();

      if (kDebugMode) {
        print('✅ Synced ${pendingOrders.length} pending orders');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to sync pending orders: $e');
      }
    }
  }

  /// Update last sync time
  Future<void> _updateLastSyncTime() async {
    final now = DateTime.now().toIso8601String();
    await _prefs.setString(_lastSyncKey, now);
  }

  /// Get last sync time
  DateTime? getLastSyncTime() {
    final timeString = _prefs.getString(_lastSyncKey);
    if (timeString == null) return null;

    try {
      return DateTime.parse(timeString);
    } catch (e) {
      return null;
    }
  }

  /// Clear all cached data
  Future<void> clearCache() async {
    await _prefs.remove(_restaurantsCacheKey);
    await _prefs.remove(_cartCacheKey);
    await _prefs.remove(_pendingOrdersKey);
    await _prefs.remove(_lastSyncKey);

    if (kDebugMode) {
      print('✅ Cleared all cached data');
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(ConnectivityResult result) async {
    if (result != ConnectivityResult.none) {
      // Device came online, sync pending data
      if (kDebugMode) {
        print('📡 Device came online, syncing data...');
      }
      await syncPendingOrders();
    } else {
      if (kDebugMode) {
        print('📴 Device went offline');
      }
    }
  }

  /// Get cache statistics
  Future<Map<String, dynamic>> getCacheStats() async {
    final restaurants = await getCachedRestaurants();
    final cart = await getCachedCart();
    final pendingOrders = await getPendingOrders();
    final lastSync = getLastSyncTime();

    return {
      'cachedRestaurants': restaurants.length,
      'cachedCartItems': cart?['itemCount'] ?? 0,
      'pendingOrders': pendingOrders.length,
      'lastSyncTime': lastSync?.toIso8601String(),
      'isOnline': await isOnline(),
    };
  }

  /// Prefetch popular data for offline use
  Future<void> prefetchData() async {
    if (!await isOnline()) return;

    try {
      // Prefetch popular restaurants
      final restaurants = await FirebaseService.getData('restaurants');
      if (restaurants != null && restaurants is Map && restaurants.containsKey('documents')) {
        final docs = restaurants['documents'] as List?;
        if (docs != null && docs.isNotEmpty) {
          final restaurantObjects = docs
              .take(10) // Prefetch top 10 restaurants
              .map((doc) => Restaurant.fromJson(_convertDocument(doc)))
              .toList();
          await cacheRestaurants(restaurantObjects);
        }
      }

      if (kDebugMode) {
        print('✅ Prefetched popular data for offline use');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to prefetch data: $e');
      }
    }
  }

  /// Convert Firestore document to regular JSON
  Map<String, dynamic> _convertDocument(Map<String, dynamic> document) {
    final fields = document['fields'] as Map<String, dynamic>?;
    if (fields == null) return {};

    final result = <String, dynamic>{};

    fields.forEach((key, value) {
      if (value is Map) {
        if (value.containsKey('stringValue')) {
          result[key] = value['stringValue'];
        } else if (value.containsKey('integerValue')) {
          result[key] = int.tryParse(value['integerValue'] ?? '0') ?? 0;
        } else if (value.containsKey('doubleValue')) {
          result[key] = double.tryParse(value['doubleValue'] ?? '0.0') ?? 0.0;
        } else if (value.containsKey('booleanValue')) {
          result[key] = value['booleanValue'] ?? false;
        } else if (value.containsKey('arrayValue')) {
          final arrayValue = value['arrayValue'];
          if (arrayValue is Map && arrayValue.containsKey('values')) {
            result[key] = (arrayValue['values'] as List?)?.map((item) {
              if (item is Map && item.containsKey('stringValue')) {
                return item['stringValue'];
              }
              return item;
            }).toList();
          }
        }
      }
    });

    return result;
  }
}
