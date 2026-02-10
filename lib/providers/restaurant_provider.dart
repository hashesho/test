import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../models/restaurant.dart';
import '../services/restaurant_service.dart';
import '../services/pagination_service.dart';
import '../utils/error_handler.dart';

class RestaurantProvider extends ChangeNotifier {
  final PaginationNotifier<Restaurant> _paginationNotifier;
  
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  RestaurantProvider() : _paginationNotifier = PaginationNotifier<Restaurant>(
    fetchFunction: _fetchRestaurants,
    pageSize: 6,
  );

  List<Restaurant> get restaurants => _paginationNotifier.items;
  bool get hasReachedEnd => _paginationNotifier.hasReachedEnd;
  bool get isLoading => _isLoading || _paginationNotifier.isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String? get error => _error;

  static const String _cacheKey = 'restaurants_cache';
  static const String _cacheTimestampKey = 'restaurants_cache_timestamp';
  static const Duration _cacheExpiry = Duration(hours: 1);
  Future<void> _saveToCache(List<Restaurant> restaurants) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'restaurants': restaurants.map((r) => r.toJson()).toList(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString(_cacheKey, json.encode(cacheData));
    } catch (e) {
      if (kDebugMode) print('Error saving to cache: $e');
    }
  }

  Future<List<Restaurant>?> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheString = prefs.getString(_cacheKey);
      if (cacheString == null) return null;
      
      final cacheData = json.decode(cacheString) as Map<String, dynamic>;
      final timestamp = cacheData['timestamp'] as int;
      final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
      
      if (cacheAge > _cacheExpiry.inMilliseconds) {
        await _clearCache();
        return null;
      }
      
      final restaurantsJson = cacheData['restaurants'] as List;
      return restaurantsJson.map((r) => Restaurant.fromJson(r)).toList();
    } catch (e) {
      if (kDebugMode) print('Error loading from cache: $e');
      return null;
    }
  }

  Future<void> _clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimestampKey);
    } catch (e) {
      if (kDebugMode) print('Error clearing cache: $e');
    }
  }

  static Future<List<Restaurant>> _fetchRestaurants(int page, int pageSize) async {
    return await RestaurantService.getRestaurants(
      page: page,
      pageSize: pageSize,
      category: null, // Will be handled by the provider
      searchQuery: null, // Will be handled by the provider
    );
  }

  Future<void> loadRestaurants({bool refresh = false}) async {
    try {
      _error = null;
      _isLoading = true;
      notifyListeners();

      if (refresh) {
        await _clearCache();
        _paginationNotifier.reset();
      }

      // Try to load from cache first
      if (!refresh && _paginationNotifier.items.isEmpty) {
        final cachedRestaurants = await _loadFromCache();
        if (cachedRestaurants != null) {
          _paginationNotifier.addItems(cachedRestaurants);
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      await _paginationNotifier.loadNextPage();
      
      // Save to cache after successful load
      if (_paginationNotifier.items.isNotEmpty) {
        await _saveToCache(_paginationNotifier.items);
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) print('Error loading restaurants: $e');
      
      // Handle specific error types
      if (e.toString().contains('Network') || e.toString().contains('SocketException')) {
        throw NetworkException('Failed to load restaurants');
      } else if (e.toString().contains('Timeout')) {
        throw TimeoutException('Request timed out');
      } else if (e.toString().contains('Format') || e.toString().contains('JSON')) {
        throw FormatException('Invalid data format');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByCategory(String category) async {
    if (_selectedCategory == category) return;
    
    _selectedCategory = category;
    await _refreshWithFilters();
  }

  Future<void> search(String query) async {
    if (_searchQuery == query) return;
    
    _searchQuery = query;
    await _refreshWithFilters();
  }

  Future<void> _refreshWithFilters() async {
    try {
      _error = null;
      _isLoading = true;
      notifyListeners();

      // Create a new pagination notifier with filtered fetch function
      final filteredNotifier = PaginationNotifier<Restaurant>(
        fetchFunction: (page, pageSize) => RestaurantService.getRestaurants(
          page: page,
          pageSize: pageSize,
          category: _selectedCategory == 'All' ? null : _selectedCategory,
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        ),
        pageSize: 6,
      );

      await filteredNotifier.loadNextPage();
      
      // Replace the current notifier
      _paginationNotifier.reset();
      _paginationNotifier.addItems(filteredNotifier.items);
      
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) print('Error filtering restaurants: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadRestaurants(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> sortRestaurants(String sortKey) async {
    try {
      _error = null;
      _isLoading = true;
      notifyListeners();

      List<Restaurant> sortedRestaurants;
      switch (sortKey) {
        case 'rating':
          sortedRestaurants = List.from(_paginationNotifier.items)
            ..sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case 'deliveryTime':
          sortedRestaurants = List.from(_paginationNotifier.items)
            ..sort((a, b) => a.deliveryTime.compareTo(b.deliveryTime));
          break;
        case 'deliveryFee':
          sortedRestaurants = List.from(_paginationNotifier.items)
            ..sort((a, b) => a.deliveryFee.compareTo(b.deliveryFee));
          break;
        case 'distance':
          sortedRestaurants = List.from(_paginationNotifier.items)
            ..sort((a, b) => (a.deliveryTime).compareTo(b.deliveryTime));
          break;
        default:
          sortedRestaurants = List.from(_paginationNotifier.items);
      }

      _paginationNotifier.reset();
      for (final restaurant in sortedRestaurants) {
        _paginationNotifier.addItem(restaurant);
      }
      
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) print('Error sorting restaurants: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateRestaurantRating(String restaurantId, double newRating) {
    _paginationNotifier.updateItem(
      (restaurant) => restaurant.id == restaurantId,
      Restaurant(
        id: restaurantId,
        name: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).name,
        description: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).description,
        imageUrl: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).imageUrl,
        coverImage: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).coverImage,
        rating: newRating,
        deliveryTime: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).deliveryTime,
        deliveryFee: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).deliveryFee,
        cuisine: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).cuisine,
        address: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).address,
        isOpen: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).isOpen,
        categories: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).categories,
        facebookUrl: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).facebookUrl,
        instagramUrl: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).instagramUrl,
        phone: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).phone,
        latitude: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).latitude,
        longitude: _paginationNotifier.items.firstWhere((r) => r.id == restaurantId).longitude,
      ),
    );
  }
}
