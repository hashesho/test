import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../services/restaurant_service.dart';
import '../services/pagination_service.dart';
import '../services/menu_cache.dart';

class MenuProvider extends ChangeNotifier {
  final PaginationNotifier<FoodItem> _paginationNotifier;
  String _restaurantId = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String? _error;

  MenuProvider() : _paginationNotifier = PaginationNotifier<FoodItem>(
    fetchFunction: _fetchMenuItems,
    pageSize: 8,
  );

  List<FoodItem> get menuItems => _paginationNotifier.items;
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

  Future<void> _refreshWithFilters() async {
    try {
      _error = null;
      _isLoading = true;
      notifyListeners();

      // Create a new pagination notifier with filtered fetch function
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
      
      // Replace the current notifier
      _paginationNotifier.reset();
      for (final item in filteredNotifier.items) {
        _paginationNotifier.addItem(item);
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
