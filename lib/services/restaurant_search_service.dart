/// Advanced search and filtering system for restaurants
class RestaurantSearchService {
  static const List<String> _supportedCuisines = [
    'Italian',
    'Chinese',
    'Japanese',
    'Mexican',
    'Indian',
    'American',
    'Mediterranean',
    'Thai',
    'Korean',
    'Middle Eastern',
    'Fast Food',
    'Healthy',
    'Vegetarian',
    'Vegan',
  ];

  /// Search restaurants with advanced filters
  static Future<List<Map<String, dynamic>>> searchRestaurants({
    String? query,
    List<String>? cuisines,
    double? minRating,
    double? maxDeliveryTime,
    double? minPrice,
    double? maxPrice,
    bool? freeDelivery,
    String? sortBy, // 'rating', 'deliveryTime', 'price', 'distance'
    bool? sortAscending,
    int? limit,
    int? offset,
  }) async {
    try {
      // Get all restaurants from cache or Firebase
      List<Map<String, dynamic>> restaurants = [];

      // Try offline cache first
      final cachedRestaurants = await OfflineManager().getCachedRestaurants();
      if (cachedRestaurants.isNotEmpty) {
        restaurants = cachedRestaurants.map((r) => r.toJson()).toList();
      } else {
        // Fetch from Firebase
        final firebaseData = await FirebaseService.getData('restaurants');
        if (firebaseData is Map && firebaseData.containsKey('documents')) {
          final docs = firebaseData['documents'] as List;
          restaurants = docs.map((doc) {
            final fields = doc['fields'] ?? {};
            return _convertFirestoreDocument(fields);
          }).toList();

          // Cache for offline use
          final restaurantObjects = restaurants.map((json) => Restaurant.fromJson(json)).toList();
          await OfflineManager().cacheRestaurants(restaurantObjects);
        }
      }

      // Apply filters
      restaurants = _applyFilters(restaurants, query: query, cuisines: cuisines, minRating: minRating, maxDeliveryTime: maxDeliveryTime, minPrice: minPrice, maxPrice: maxPrice, freeDelivery: freeDelivery);

      // Apply sorting
      restaurants = _applySorting(restaurants, sortBy: sortBy, sortAscending: sortAscending ?? false);

      // Apply pagination
      if (offset != null && offset > 0) {
        restaurants = restaurants.skip(offset).toList();
      }
      if (limit != null && limit > 0) {
        restaurants = restaurants.take(limit).toList();
      }

      return restaurants;
    } catch (e) {
      throw AppException.unknown('Failed to search restaurants', originalError: e);
    }
  }

  /// Apply search and filter criteria
  static List<Map<String, dynamic>> _applyFilters(
    List<Map<String, dynamic>> restaurants, {
    String? query,
    List<String>? cuisines,
    double? minRating,
    double? maxDeliveryTime,
    double? minPrice,
    double? maxPrice,
    bool? freeDelivery,
  }) {
    return restaurants.where((restaurant) {
      // Text search
      if (query != null && query.isNotEmpty) {
        final name = restaurant['name']?.toString().toLowerCase() ?? '';
        final description = restaurant['description']?.toString().toLowerCase() ?? '';
        final cuisine = restaurant['cuisine']?.toString().toLowerCase() ?? '';

        final searchTerm = query.toLowerCase();
        if (!name.contains(searchTerm) &&
            !description.contains(searchTerm) &&
            !cuisine.contains(searchTerm)) {
          return false;
        }
      }

      // Cuisine filter
      if (cuisines != null && cuisines.isNotEmpty) {
        final restaurantCuisine = restaurant['cuisine']?.toString();
        if (restaurantCuisine == null || !cuisines.contains(restaurantCuisine)) {
          return false;
        }
      }

      // Rating filter
      if (minRating != null) {
        final rating = restaurant['rating'] as double?;
        if (rating == null || rating < minRating) {
          return false;
        }
      }

      // Delivery time filter
      if (maxDeliveryTime != null) {
        final deliveryTime = restaurant['deliveryTime'] as int?;
        if (deliveryTime == null || deliveryTime > maxDeliveryTime) {
          return false;
        }
      }

      // Price range filter
      if (minPrice != null || maxPrice != null) {
        final price = restaurant['price'] as double?;
        if (price == null) return false;

        if (minPrice != null && price < minPrice) return false;
        if (maxPrice != null && price > maxPrice) return false;
      }

      // Free delivery filter
      if (freeDelivery == true) {
        final deliveryFee = restaurant['deliveryFee'] as double?;
        if (deliveryFee != null && deliveryFee > 0) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Apply sorting to results
  static List<Map<String, dynamic>> _applySorting(
    List<Map<String, dynamic>> restaurants, {
    String? sortBy,
    required bool sortAscending,
  }) {
    if (sortBy == null) return restaurants;

    restaurants.sort((a, b) {
      dynamic valueA, valueB;

      switch (sortBy) {
        case 'rating':
          valueA = a['rating'] as double?;
          valueB = b['rating'] as double?;
          break;
        case 'deliveryTime':
          valueA = a['deliveryTime'] as int?;
          valueB = b['deliveryTime'] as int?;
          break;
        case 'price':
          valueA = a['price'] as double?;
          valueB = b['price'] as double?;
          break;
        case 'distance':
          valueA = a['distance'] as double?;
          valueB = b['distance'] as double?;
          break;
        case 'name':
        default:
          valueA = a['name']?.toString().toLowerCase();
          valueB = b['name']?.toString().toLowerCase();
          break;
      }

      // Handle null values
      if (valueA == null && valueB == null) return 0;
      if (valueA == null) return sortAscending ? -1 : 1;
      if (valueB == null) return sortAscending ? 1 : -1;

      // Compare values
      if (valueA is String && valueB is String) {
        return sortAscending ? valueA.compareTo(valueB) : valueB.compareTo(valueA);
      } else if (valueA is num && valueB is num) {
        return sortAscending ? valueA.compareTo(valueB) : valueB.compareTo(valueA);
      }

      return 0;
    });

    return restaurants;
  }

  /// Get popular search suggestions
  static Future<List<String>> getSearchSuggestions(String query) async {
    if (query.isEmpty) return [];

    try {
      final restaurants = await searchRestaurants(limit: 20);
      final suggestions = <String>{};

      for (final restaurant in restaurants) {
        final name = restaurant['name']?.toString() ?? '';
        final cuisine = restaurant['cuisine']?.toString() ?? '';

        // Add restaurant names that match
        if (name.toLowerCase().contains(query.toLowerCase())) {
          suggestions.add(name);
        }

        // Add cuisines that match
        if (cuisine.toLowerCase().contains(query.toLowerCase())) {
          suggestions.add(cuisine);
        }
      }

      return suggestions.take(10).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get available filter options based on current restaurants
  static Future<Map<String, dynamic>> getFilterOptions() async {
    try {
      final restaurants = await searchRestaurants(limit: 100);

      final cuisines = <String>{};
      double minPrice = double.infinity;
      double maxPrice = 0;
      double minRating = 5.0;
      double maxRating = 0;
      int minDeliveryTime = 999;
      int maxDeliveryTime = 0;

      for (final restaurant in restaurants) {
        // Collect cuisines
        final cuisine = restaurant['cuisine']?.toString();
        if (cuisine != null && cuisine.isNotEmpty) {
          cuisines.add(cuisine);
        }

        // Price range
        final price = restaurant['price'] as double?;
        if (price != null) {
          minPrice = price < minPrice ? price : minPrice;
          maxPrice = price > maxPrice ? price : maxPrice;
        }

        // Rating range
        final rating = restaurant['rating'] as double?;
        if (rating != null) {
          minRating = rating < minRating ? rating : minRating;
          maxRating = rating > maxRating ? rating : maxRating;
        }

        // Delivery time range
        final deliveryTime = restaurant['deliveryTime'] as int?;
        if (deliveryTime != null) {
          minDeliveryTime = deliveryTime < minDeliveryTime ? deliveryTime : minDeliveryTime;
          maxDeliveryTime = deliveryTime > maxDeliveryTime ? deliveryTime : maxDeliveryTime;
        }
      }

      return {
        'cuisines': cuisines.toList()..sort(),
        'priceRange': {'min': minPrice == double.infinity ? 0 : minPrice, 'max': maxPrice},
        'ratingRange': {'min': minRating, 'max': maxRating},
        'deliveryTimeRange': {'min': minDeliveryTime == 999 ? 0 : minDeliveryTime, 'max': maxDeliveryTime},
      };
    } catch (e) {
      return {
        'cuisines': _supportedCuisines,
        'priceRange': {'min': 0.0, 'max': 100.0},
        'ratingRange': {'min': 0.0, 'max': 5.0},
        'deliveryTimeRange': {'min': 0, 'max': 120},
      };
    }
  }

  /// Convert Firestore document to regular map
  static Map<String, dynamic> _convertFirestoreDocument(Map<String, dynamic> fields) {
    final result = <String, dynamic>{};

    fields.forEach((key, value) {
      if (value is Map) {
        if (value.containsKey('stringValue')) {
          result[key] = value['stringValue'];
        } else if (value.containsKey('integerValue')) {
          result[key] = int.tryParse(value['integerValue']);
        } else if (value.containsKey('doubleValue')) {
          result[key] = double.tryParse(value['doubleValue']);
        } else if (value.containsKey('booleanValue')) {
          result[key] = value['booleanValue'];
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

  /// Get supported cuisines
  static List<String> getSupportedCuisines() {
    return _supportedCuisines;
  }

  /// Search restaurants by location (placeholder for future GPS integration)
  static Future<List<Map<String, dynamic>>> searchNearby({
    double? latitude,
    double? longitude,
    double? radiusKm,
    int limit = 20,
  }) async {
    // TODO: Implement location-based search
    // For now, return all restaurants within limit
    return searchRestaurants(limit: limit);
  }
}
