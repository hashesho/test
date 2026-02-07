import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' as cloud_firestore;
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/order.dart';
import '../models/review.dart';
import '../models/user_profile.dart';
import '../models/user_address.dart';

class FirestoreService {
  static final cloud_firestore.FirebaseFirestore _firestore = cloud_firestore.FirebaseFirestore.instance;
  
  // Restaurant operations
  static Future<List<Restaurant>> getRestaurants({
    String? cuisine,
    String? category,
    double? minRating,
    double? maxRating,
    bool? isOpen,
    int? limit,
    cloud_firestore.DocumentSnapshot? lastDocument,
    cloud_firestore.Query? Function(cloud_firestore.Query)? orderBy,
  }) async {
    try {
      cloud_firestore.Query query = _firestore.collection('restaurants');
      
      // Apply filters
      if (cuisine != null) {
        query = query.where('cuisine', isEqualTo: cuisine);
      }
      if (category != null) {
        query = query.where('categories', arrayContains: [category]);
      }
      if (minRating != null) {
        query = query.where('rating', isGreaterThanOrEqualTo: minRating);
      }
      if (maxRating != null) {
        query = query.where('rating', isLessThanOrEqualTo: maxRating);
      }
      if (isOpen != null) {
        query = query.where('isOpen', isEqualTo: isOpen);
      }
      
      // Apply ordering
      if (orderBy != null) {
        query = orderBy(query);
      }
      
      // Apply pagination
      if (limit != null) {
        query = query.limit(limit);
      }
      
      // Apply cursor for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }
      
      final snapshot = await query.get();
      final restaurants = snapshot.docs
          .map((doc) => Restaurant.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return restaurants;
    } catch (e) {
      print('Error fetching restaurants: $e');
      return [];
    }
  }
  
  static Future<Restaurant?> getRestaurant(String restaurantId) async {
    try {
      final doc = await _firestore.collection('restaurants').doc(restaurantId).get();
      if (doc.exists) {
        return Restaurant.fromFirebase(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching restaurant: $e');
      return null;
    }
  }
  
  // Menu items operations
  static Future<List<FoodItem>> getMenuItems({
    String? restaurantId,
    String? category,
    bool? isAvailable,
    bool? isVegetarian,
    bool? isVegan,
    int? limit,
    cloud_firestore.DocumentSnapshot? lastDocument,
  }) async {
    try {
      cloud_firestore.Query query = _firestore.collection('menuItems');
      
      // Apply filters
      if (restaurantId != null) {
        query = query.where('restaurantId', isEqualTo: restaurantId);
      }
      if (category != null) {
        query = query.where('category', isEqualTo: category);
      }
      if (isAvailable != null) {
        query = query.where('isAvailable', isEqualTo: isAvailable);
      }
      if (isVegetarian != null) {
        query = query.where('isVegetarian', isEqualTo: isVegetarian);
      }
      if (isVegan != null) {
        query = query.where('isVegan', isEqualTo: isVegan);
      }
      
      // Apply pagination
      if (limit != null) {
        query = query.limit(limit);
      }
      
      // Apply cursor for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }
      
      final snapshot = await query.get();
      final menuItems = snapshot.docs
          .map((doc) => FoodItem.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return menuItems;
    } catch (e) {
      print('Error fetching menu items: $e');
      return [];
    }
  }
  
  // Order operations
  static Future<List<Order>> getUserOrders(String userId, {
    OrderStatus? status,
    String? restaurantId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    cloud_firestore.DocumentSnapshot? lastDocument,
  }) async {
    try {
      cloud_firestore.Query query = _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId);
      
      // Apply filters
      if (status != null) {
        query = query.where('status', isEqualTo: status.toString());
      }
      if (restaurantId != null) {
        query = query.where('restaurantId', isEqualTo: restaurantId);
      }
      if (startDate != null) {
        query = query.where('orderDate', isGreaterThanOrEqualTo: startDate);
      }
      if (endDate != null) {
        query = query.where('orderDate', isLessThanOrEqualTo: endDate);
      }
      
      // Apply ordering (most recent first)
      query = query.orderBy('orderDate', descending: true);
      
      // Apply pagination
      if (limit != null) {
        query = query.limit(limit);
      }
      
      // Apply cursor for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }
      
      final snapshot = await query.get();
      final orders = snapshot.docs
          .map((doc) => Order.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return orders;
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }
  
  static Future<Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return Order.fromFirebase(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching order: $e');
      return null;
    }
  }
  
  // Review operations
  static Future<List<Review>> getRestaurantReviews(String restaurantId, {
    int? minRating,
    int? maxRating,
    int? limit,
    cloud_firestore.DocumentSnapshot? lastDocument,
  }) async {
    try {
      cloud_firestore.Query query = _firestore
          .collection('reviews')
          .where('restaurantId', isEqualTo: restaurantId);
      
      // Apply filters
      if (minRating != null) {
        query = query.where('rating', isGreaterThanOrEqualTo: minRating);
      }
      if (maxRating != null) {
        query = query.where('rating', isLessThanOrEqualTo: maxRating);
      }
      
      // Apply ordering
      query = query.orderBy('reviewDate', descending: true);
      
      // Apply pagination
      if (limit != null) {
        query = query.limit(limit);
      }
      
      // Apply cursor for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }
      
      final snapshot = await query.get();
      final reviews = snapshot.docs
          .map((doc) => Review.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return reviews;
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }
  
  // User profile operations
  static Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('userProfiles').doc(userId).get();
      if (doc.exists) {
        return UserProfile.fromFirebase(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }
  
  static Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('userProfiles').doc(userId).update(data);
    } catch (e) {
      print('Error updating user profile: $e');
    }
  }
  
  // User addresses operations
  static Future<List<UserAddress>> getUserAddresses(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .get();
      
      final addresses = snapshot.docs
          .map((doc) => UserAddress.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return addresses;
    } catch (e) {
      print('Error fetching user addresses: $e');
      return [];
    }
  }
  
  static Future<void> addUserAddress(String userId, UserAddress address) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(address.id)
          .set(address.toFirebase());
    } catch (e) {
      print('Error adding user address: $e');
    }
  }
  
  static Future<void> updateUserAddress(String userId, String addressId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .update(data);
    } catch (e) {
      print('Error updating user address: $e');
    }
  }
  
  static Future<void> deleteUserAddress(String userId, String addressId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    } catch (e) {
      print('Error deleting user address: $e');
    }
  }
  
  // Cart operations
  static Future<Map<String, dynamic>?> getUserCart(String userId) async {
    try {
      final doc = await _firestore.collection('cart').doc(userId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching user cart: $e');
      return null;
    }
  }
  
  static Future<void> updateUserCart(String userId, Map<String, dynamic> cartData) async {
    try {
      await _firestore.collection('cart').doc(userId).set(cartData);
    } catch (e) {
      print('Error updating user cart: $e');
    }
  }
  
  static Future<void> clearUserCart(String userId) async {
    try {
      await _firestore.collection('cart').doc(userId).delete();
    } catch (e) {
      print('Error clearing user cart: $e');
    }
  }
  
  // Real-time listeners
  static Stream<List<Restaurant>> watchRestaurants({
    String? cuisine,
    String? category,
    double? minRating,
    double? maxRating,
    bool? isOpen,
  }) {
    cloud_firestore.Query query = _firestore.collection('restaurants');
    
    // Apply filters
    if (cuisine != null) {
      query = query.where('cuisine', isEqualTo: cuisine);
    }
    if (category != null) {
      query = query.where('categories', arrayContains: [category]);
    }
    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }
    if (maxRating != null) {
      query = query.where('rating', isLessThanOrEqualTo: maxRating);
    }
    if (isOpen != null) {
      query = query.where('isOpen', isEqualTo: isOpen);
    }
    
    return query.snapshots().map((snapshot) => 
      snapshot.docs.map((doc) => Restaurant.fromFirebase(doc.data() as Map<String, dynamic>)).toList()
    );
  }
  
  static Stream<List<Order>> watchUserOrders(String userId, {
    OrderStatus? status,
    String? restaurantId,
  }) {
    cloud_firestore.Query query = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId);
    
    // Apply filters
    if (status != null) {
      query = query.where('status', isEqualTo: status.toString());
    }
    if (restaurantId != null) {
      query = query.where('restaurantId', isEqualTo: restaurantId);
    }
    
    // Apply ordering (most recent first)
    query = query.orderBy('orderDate', descending: true);
    
    return query.snapshots().map((snapshot) => 
      snapshot.docs.map((doc) => Order.fromFirebase(doc.data() as Map<String, dynamic>)).toList()
    );
  }
  
  static Stream<UserProfile?> watchUserProfile(String userId) {
    return _firestore
        .collection('userProfiles')
        .doc(userId)
        .snapshots()
        .map((snapshot) => snapshot.exists 
            ? UserProfile.fromFirebase(snapshot.data() as Map<String, dynamic>)
            : null);
  }
  
  static Stream<List<UserAddress>> watchUserAddresses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserAddress.fromFirebase(doc.data() as Map<String, dynamic>))
            .toList());
  }
  
  static Stream<Map<String, dynamic>?> watchUserCart(String userId) {
    return _firestore
        .collection('cart')
        .doc(userId)
        .snapshots()
        .map((snapshot) => snapshot.exists 
            ? snapshot.data() as Map<String, dynamic>
            : null);
  }
  
  // Search operations
  static Future<List<Restaurant>> searchRestaurants(String query) async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .where('name', isGreaterThanOrEqualTo: query)
          .orderBy('name')
          .limit(10)
          .get();
      
      final restaurants = snapshot.docs
          .map((doc) => Restaurant.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return restaurants;
    } catch (e) {
      print('Error searching restaurants: $e');
      return [];
    }
  }
  
  static Future<List<FoodItem>> searchMenuItems(String query) async {
    try {
      final snapshot = await _firestore
          .collection('menuItems')
          .where('name', isGreaterThanOrEqualTo: query)
          .orderBy('name')
          .limit(20)
          .get();
      
      final menuItems = snapshot.docs
          .map((doc) => FoodItem.fromFirebase(doc.data() as Map<String, dynamic>))
          .toList();
      
      return menuItems;
    } catch (e) {
      print('Error searching menu items: $e');
      return [];
    }
  }
  
  // Analytics operations
  static Future<Map<String, dynamic>> getRestaurantAnalytics(String restaurantId) async {
    try {
      final doc = await _firestore.collection('restaurants').doc(restaurantId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'totalOrders': data['totalOrders'] ?? 0,
          'totalRevenue': data['totalRevenue'] ?? 0.0,
          'averageRating': data['averageRating'] ?? 0.0,
          'popularityScore': data['popularityScore'] ?? 0.0,
          'qrScanCount': data['qrCodeUsage']?['scanCount'] ?? 0,
          'lastUpdated': data['updatedAt'],
        };
      }
      return {};
    } catch (e) {
      print('Error fetching restaurant analytics: $e');
      return {};
    }
  }
  
  static Future<Map<String, dynamic>> getUserAnalytics(String userId) async {
    try {
      final doc = await _firestore.collection('userProfiles').doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'orderHistory': data['orderHistory'] ?? {},
          'totalOrders': data['orderHistory']?['totalOrders'] ?? 0,
          'totalSpent': data['orderHistory']?['totalSpent'] ?? 0.0,
          'averageOrderValue': data['orderHistory']?['averageOrderValue'] ?? 0.0,
          'favoriteRestaurantId': data['orderHistory']?['favoriteRestaurantId'],
          'loyaltyPoints': data['orderHistory']?['loyaltyPoints'] ?? 0,
          'membershipLevel': data['orderHistory']?['membershipLevel'] ?? 'bronze',
        };
      }
      return {};
    } catch (e) {
      print('Error fetching user analytics: $e');
      return {};
    }
  }
}
