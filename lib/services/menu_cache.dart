import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';
import '../models/restaurant.dart';

class MenuCache {
  static const String _menuCachePrefix = 'menu_cache_';
  static const String _menuTimestampPrefix = 'menu_timestamp_';
  static const Duration _cacheExpiry = Duration(hours: 24); // Cache for 24 hours
  
  // Cache menu items for a restaurant
  static Future<void> cacheMenu(String restaurantId, List<FoodItem> menuItems) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Convert menu items to JSON
      final menuJson = menuItems.map((item) => item.toJson()).toList();
      final menuString = json.encode(menuJson);
      
      // Save menu data
      await prefs.setString('$_menuCachePrefix$restaurantId', menuString);
      
      // Save timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt('$_menuTimestampPrefix$restaurantId', timestamp);
      
      if (kDebugMode) {
        print('Menu cached for restaurant: $restaurantId (${menuItems.length} items)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error caching menu: $e');
      }
    }
  }
  
  // Get cached menu items
  static Future<List<FoodItem>?> getCachedMenu(String restaurantId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check if cache exists and is not expired
      final menuString = prefs.getString('$_menuCachePrefix$restaurantId');
      final timestamp = prefs.getInt('$_menuTimestampPrefix$restaurantId');
      
      if (menuString == null || timestamp == null) {
        return null;
      }
      
      // Check if cache is expired
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      if (DateTime.now().difference(cacheTime) > _cacheExpiry) {
        // Cache expired, remove it
        await clearMenuCache(restaurantId);
        return null;
      }
      
      // Parse cached menu
      final menuJson = json.decode(menuString) as List;
      final menuItems = menuJson.map((item) => FoodItem.fromJson(item)).toList();
      
      if (kDebugMode) {
        print('Menu loaded from cache: $restaurantId (${menuItems.length} items)');
      }
      
      return menuItems;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading cached menu: $e');
      }
      return null;
    }
  }
  
  // Check if menu is cached and not expired
  static Future<bool> isMenuCached(String restaurantId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getInt('$_menuTimestampPrefix$restaurantId');
      
      if (timestamp == null) {
        return false;
      }
      
      // Check if cache is expired
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return DateTime.now().difference(cacheTime) <= _cacheExpiry;
    } catch (e) {
      return false;
    }
  }
  
  // Clear cache for specific restaurant
  static Future<void> clearMenuCache(String restaurantId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_menuCachePrefix$restaurantId');
      await prefs.remove('$_menuTimestampPrefix$restaurantId');
      
      if (kDebugMode) {
        print('Menu cache cleared for restaurant: $restaurantId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing menu cache: $e');
      }
    }
  }
  
  // Clear all menu caches
  static Future<void> clearAllMenuCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key.startsWith(_menuCachePrefix) || key.startsWith(_menuTimestampPrefix)) {
          await prefs.remove(key);
        }
      }
      
      if (kDebugMode) {
        print('All menu caches cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing all menu caches: $e');
      }
    }
  }
  
  // Get cache size info
  static Future<Map<String, dynamic>> getCacheInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      int cachedMenus = 0;
      int totalItems = 0;
      
      for (final key in keys) {
        if (key.startsWith(_menuCachePrefix)) {
          cachedMenus++;
          final menuString = prefs.getString(key);
          if (menuString != null) {
            final menuJson = json.decode(menuString) as List;
            totalItems += menuJson.length;
          }
        }
      }
      
      return {
        'cachedRestaurants': cachedMenus,
        'totalMenuItems': totalItems,
        'cacheExpiry': _cacheExpiry.inHours,
      };
    } catch (e) {
      return {
        'cachedRestaurants': 0,
        'totalMenuItems': 0,
        'cacheExpiry': _cacheExpiry.inHours,
        'error': e.toString(),
      };
    }
  }
  
  // Refresh menu cache (force update)
  static Future<List<FoodItem>?> refreshMenuCache(
    String restaurantId,
    Future<List<FoodItem>> Function() fetchMenu,
  ) async {
    try {
      // Clear existing cache
      await clearMenuCache(restaurantId);
      
      // Fetch fresh menu
      final menuItems = await fetchMenu();
      
      // Cache new menu
      await cacheMenu(restaurantId, menuItems);
      
      return menuItems;
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing menu cache: $e');
      }
      return null;
    }
  }
  
  // Preload popular restaurant menus
  static Future<void> preloadPopularMenus(
    List<String> restaurantIds,
    Future<List<FoodItem>> Function(String) fetchMenu,
  ) async {
    for (final restaurantId in restaurantIds) {
      try {
        final isCached = await isMenuCached(restaurantId);
        if (!isCached) {
          final menuItems = await fetchMenu(restaurantId);
          await cacheMenu(restaurantId, menuItems);
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error preloading menu for $restaurantId: $e');
        }
      }
    }
  }
}
