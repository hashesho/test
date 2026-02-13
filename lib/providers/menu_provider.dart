import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../models/category_model.dart';
import '../services/restaurant_service.dart';
import '../services/pagination_service.dart';
import '../services/menu_cache.dart';

class MenuProvider extends ChangeNotifier {
  final PaginationNotifier<FoodItem> _paginationNotifier;
  String _restaurantId = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String? _error;
  List<FoodItem> _allMenuItems = []; // Store all items for category creation

  MenuProvider() : _paginationNotifier = PaginationNotifier<FoodItem>(
    fetchFunction: _fetchMenuItems,
    pageSize: 8,
  );

  List<FoodItem> get menuItems => _getSortedMenuItems(_paginationNotifier.items);
  List<FoodItem> get allMenuItems => _allMenuItems; // Public access to all items
  
  List<FoodItem> _getSortedMenuItems(List<FoodItem> items) {
    if (_selectedCategory == 'All') {
      // Group by category and sort by rating within each group
      final grouped = <String, List<FoodItem>>{};
      for (final item in items) {
        grouped.putIfAbsent(item.category, () => []).add(item);
      }
      
      // Sort categories alphabetically
      final sortedCategories = grouped.keys.toList()..sort();
      
      // Flatten with sorted items within each category
      final result = <FoodItem>[];
      for (final category in sortedCategories) {
        final categoryItems = grouped[category]!;
        categoryItems.sort((a, b) => b.rating.compareTo(a.rating)); // Sort by rating descending
        result.addAll(categoryItems);
      }
      return result;
    } else {
      // Single category: sort by rating descending
      final sortedItems = List<FoodItem>.from(items);
      sortedItems.sort((a, b) => b.rating.compareTo(a.rating));
      return sortedItems;
    }
  }
  bool get hasReachedEnd => _paginationNotifier.hasReachedEnd;
  bool get isLoading => _isLoading || _paginationNotifier.isLoading;
  String get selectedCategory => _selectedCategory;
  String get restaurantId => _restaurantId;
  String? get error => _error;

  static Future<List<FoodItem>> _fetchMenuItems(int page, int pageSize) {
    return RestaurantService.getMenuItems(
      restaurantId: '', // Will be handled by the provider
      page: page,
      pageSize: pageSize,
      category: null, // Will be handled by the provider
    );
  }

  Future<void> loadMenuItems(String restaurantId, {bool refresh = false}) async {
    if (_restaurantId != restaurantId || refresh) {
      _restaurantId = restaurantId;
      _selectedCategory = 'All';
      
      // Try to load from cache first (unless forcing refresh)
      if (!refresh) {
        final cachedMenu = await MenuCache.getCachedMenu(restaurantId);
        if (cachedMenu != null) {
          _paginationNotifier.reset();
          for (final item in cachedMenu) {
            _paginationNotifier.addItem(item);
          }
          _allMenuItems = List.from(cachedMenu); // Store all items from cache
          _isLoading = false;
          notifyListeners();
          
          // Load fresh data in background
          _refreshWithFilters();
          return;
        }
      }
      
      await _refreshWithFilters();
    }
  }

  Future<void> filterByCategory(String category) async {
    if (_selectedCategory == category) return;
    
    _selectedCategory = category;
    await _refreshWithFilters();
  }

  List<FoodItem> getPopularItems() {
    return _allMenuItems.where((item) => item.rating > 4.0).toList();
  }

  Future<void> _refreshWithFilters() async {
    try {
      _error = null;
      _isLoading = true;
      notifyListeners();

      List<FoodItem> itemsToUse;
      
      // Handle special categories
      if (_selectedCategory == 'Popular') {
        itemsToUse = getPopularItems();
      } else if (_selectedCategory == 'Nearby') {
        // Simple nearby logic - in real app, use proper distance calculation
        itemsToUse = _allMenuItems.where((item) => item.isAvailable).toList();
      } else {
        // Regular category filtering
        final filteredNotifier = PaginationNotifier<FoodItem>(
          fetchFunction: (page, pageSize) => RestaurantService.getMenuItems(
            restaurantId: _restaurantId,
            page: page,
            pageSize: pageSize,
            category: _selectedCategory == 'All' ? null : _selectedCategory,
          ),
          pageSize: 8,
        );

        await filteredNotifier.loadNextPage();
        itemsToUse = filteredNotifier.items;
      }
      
      // Replace the current notifier
      _paginationNotifier.reset();
      for (final item in itemsToUse) {
        _paginationNotifier.addItem(item);
      }
      
      // Store all menu items for category creation (only when loading "All")
      if (_selectedCategory == 'All') {
        _allMenuItems = List.from(_paginationNotifier.items);
      }
      
      // Cache the loaded menu items
      if (_selectedCategory == 'All' && _paginationNotifier.items.isNotEmpty) {
        await MenuCache.cacheMenu(_restaurantId, _paginationNotifier.items);
      }
      
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) print('Error filtering menu items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreItems() async {
    if (_restaurantId.isEmpty) return;
    
    try {
      await _paginationNotifier.loadNextPage();
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) print('Error loading more menu items: $e');
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (_restaurantId.isEmpty) return;
    await loadMenuItems(_restaurantId, refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  List<String> getAvailableCategories() {
    final Set<String> categories = <String>{'All'};
    for (final item in _paginationNotifier.items) {
      categories.add(item.category);
    }
    return categories.toList()..sort();
  }

  List<CategoryModel> getCategoriesWithIcons(BuildContext context) {
    // Always use all menu items for category creation, not filtered items
    return CategoryModel.createCategoryList(_allMenuItems, context);
  }

  CategoryModel? getSelectedCategoryModel(BuildContext context) {
    final categories = getCategoriesWithIcons(context);
    try {
      return categories.firstWhere((category) => category.name == _selectedCategory);
    } catch (e) {
      return null;
    }
  }

  void updateItemRating(String itemId, double newRating) {
    _paginationNotifier.updateItem(
      (item) => item.id == itemId,
      FoodItem(
        id: itemId,
        name: _paginationNotifier.items.firstWhere((i) => i.id == itemId).name,
        description: _paginationNotifier.items.firstWhere((i) => i.id == itemId).description,
        imageUrl: _paginationNotifier.items.firstWhere((i) => i.id == itemId).imageUrl,
        price: _paginationNotifier.items.firstWhere((i) => i.id == itemId).price,
        category: _paginationNotifier.items.firstWhere((i) => i.id == itemId).category,
        ingredients: _paginationNotifier.items.firstWhere((i) => i.id == itemId).ingredients,
        allergens: _paginationNotifier.items.firstWhere((i) => i.id == itemId).allergens,
        isAvailable: _paginationNotifier.items.firstWhere((i) => i.id == itemId).isAvailable,
        isVegetarian: _paginationNotifier.items.firstWhere((i) => i.id == itemId).isVegetarian,
        isVegan: _paginationNotifier.items.firstWhere((i) => i.id == itemId).isVegan,
        isGlutenFree: _paginationNotifier.items.firstWhere((i) => i.id == itemId).isGlutenFree,
        preparationTime: _paginationNotifier.items.firstWhere((i) => i.id == itemId).preparationTime,
        rating: newRating,
        reviewCount: _paginationNotifier.items.firstWhere((i) => i.id == itemId).reviewCount,
        variations: _paginationNotifier.items.firstWhere((i) => i.id == itemId).variations,
      ),
    );
  }

  // Cache management methods
  Future<bool> isMenuCached() async {
    if (_restaurantId.isEmpty) return false;
    return await MenuCache.isMenuCached(_restaurantId);
  }

  Future<void> clearCache() async {
    if (_restaurantId.isNotEmpty) {
      await MenuCache.clearMenuCache(_restaurantId);
    }
  }

  Future<void> refreshCache() async {
    if (_restaurantId.isNotEmpty) {
      await MenuCache.refreshMenuCache(
        _restaurantId,
        () async {
          await _refreshWithFilters();
          return _paginationNotifier.items;
        },
      );
    }
  }
}
