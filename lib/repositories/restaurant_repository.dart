import '../models/restaurant.dart';
import '../services/firebase_service.dart';
import '../utils/app_exceptions.dart';

/// Repository pattern for restaurant data management
abstract class RestaurantRepository {
  Future<List<Restaurant>> getRestaurants({
    int limit = 20,
    int offset = 0,
  });

  Future<Restaurant?> getRestaurant(String id);

  Future<List<Restaurant>> searchRestaurants(String query);

  Future<List<Restaurant>> getNearbyRestaurants({
    double? latitude,
    double? longitude,
    double radiusKm = 10.0,
  });

  Future<void> createRestaurant(Restaurant restaurant);

  Future<void> updateRestaurant(Restaurant restaurant);

  Future<void> deleteRestaurant(String id);
}

/// Firebase implementation of restaurant repository
class FirebaseRestaurantRepository implements RestaurantRepository {
  static const String _collection = 'restaurants';

  @override
  Future<List<Restaurant>> getRestaurants({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final data = await FirebaseService.getData(_collection);
      if (data == null || data['documents'] == null) {
        return [];
      }

      final documents = data['documents'] as List;
      final restaurants = documents
          .map((doc) => Restaurant.fromJson(_convertDocument(doc)))
          .skip(offset)
          .take(limit)
          .toList();

      return restaurants;
    } catch (e) {
      throw AppException.firestore('Failed to fetch restaurants', originalError: e);
    }
  }

  @override
  Future<Restaurant?> getRestaurant(String id) async {
    try {
      final data = await FirebaseService.getData('$_collection/$id');
      if (data == null) return null;

      return Restaurant.fromJson(_convertDocument({'fields': data}));
    } catch (e) {
      throw AppException.firestore('Failed to fetch restaurant', originalError: e);
    }
  }

  @override
  Future<List<Restaurant>> searchRestaurants(String query) async {
    try {
      // For now, fetch all and filter client-side
      // In a real implementation, this would use Firestore queries
      final allRestaurants = await getRestaurants(limit: 100);
      final lowercaseQuery = query.toLowerCase();

      return allRestaurants.where((restaurant) {
        return restaurant.name.toLowerCase().contains(lowercaseQuery) ||
               restaurant.description.toLowerCase().contains(lowercaseQuery) ||
               restaurant.cuisine.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      throw AppException.firestore('Failed to search restaurants', originalError: e);
    }
  }

  @override
  Future<List<Restaurant>> getNearbyRestaurants({
    double? latitude,
    double? longitude,
    double radiusKm = 10.0,
  }) async {
    try {
      // This would require geospatial queries in a real implementation
      // For now, return all restaurants
      return getRestaurants(limit: 50);
    } catch (e) {
      throw AppException.firestore('Failed to fetch nearby restaurants', originalError: e);
    }
  }

  @override
  Future<void> createRestaurant(Restaurant restaurant) async {
    try {
      await FirebaseService.setData(
        '$_collection/${restaurant.id}',
        restaurant.toJson(),
      );
    } catch (e) {
      throw AppException.firestore('Failed to create restaurant', originalError: e);
    }
  }

  @override
  Future<void> updateRestaurant(Restaurant restaurant) async {
    try {
      await FirebaseService.updateData(
        '$_collection/${restaurant.id}',
        restaurant.toJson(),
      );
    } catch (e) {
      throw AppException.firestore('Failed to update restaurant', originalError: e);
    }
  }

  @override
  Future<void> deleteRestaurant(String id) async {
    try {
      await FirebaseService.deleteData('$_collection/$id');
    } catch (e) {
      throw AppException.firestore('Failed to delete restaurant', originalError: e);
    }
  }

  /// Convert Firestore document format to regular JSON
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

/// Mock implementation for testing
class MockRestaurantRepository implements RestaurantRepository {
  final List<Restaurant> _mockRestaurants = [];

  @override
  Future<List<Restaurant>> getRestaurants({
    int limit = 20,
    int offset = 0,
  }) async {
    return _mockRestaurants.skip(offset).take(limit).toList();
  }

  @override
  Future<Restaurant?> getRestaurant(String id) async {
    return _mockRestaurants.where((r) => r.id == id).firstOrNull;
  }

  @override
  Future<List<Restaurant>> searchRestaurants(String query) async {
    final lowercaseQuery = query.toLowerCase();
    return _mockRestaurants.where((restaurant) {
      return restaurant.name.toLowerCase().contains(lowercaseQuery) ||
             restaurant.description.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  @override
  Future<List<Restaurant>> getNearbyRestaurants({
    double? latitude,
    double? longitude,
    double radiusKm = 10.0,
  }) async {
    return _mockRestaurants.take(10).toList();
  }

  @override
  Future<void> createRestaurant(Restaurant restaurant) async {
    _mockRestaurants.add(restaurant);
  }

  @override
  Future<void> updateRestaurant(Restaurant restaurant) async {
    final index = _mockRestaurants.indexWhere((r) => r.id == restaurant.id);
    if (index != -1) {
      _mockRestaurants[index] = restaurant;
    }
  }

  @override
  Future<void> deleteRestaurant(String id) async {
    _mockRestaurants.removeWhere((r) => r.id == id);
  }
}
