import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as cloud_firestore;
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/order.dart';
import '../models/review.dart';
import '../models/user_profile.dart';
import '../models/user_address.dart';
import 'firestore_service.dart';

class RestaurantProvider extends ChangeNotifier {
  List<Restaurant> _restaurants = [];
  List<FoodItem> _menuItems = [];
  List<Order> _orders = [];
  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _selectedCuisine;
  String? _selectedCategory;
  double? _minRating;
  double? _maxRating;
  bool? _filterOpen;
  String _searchQuery = '';
  cloud_firestore.DocumentSnapshot? _lastDocument;
  
  List<Restaurant> get restaurants => _restaurants;
  List<FoodItem> get menuItems => _menuItems;
  List<Order> get orders => _orders;
  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  
  // Fetch restaurants
  Future<void> fetchRestaurants({
    String? cuisine,
    String? category,
    double? minRating,
    double? maxRating,
    bool? isOpen,
    String? searchQuery,
    bool resetFilters = false,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (resetFilters) {
        _selectedCuisine = null;
        _selectedCategory = null;
        _minRating = null;
        _maxRating = null;
        _filterOpen = null;
        _searchQuery = '';
        _lastDocument = null;
      }
      
      final restaurants = await FirestoreService.getRestaurants(
        cuisine: cuisine ?? _selectedCuisine,
        category: category ?? _selectedCategory,
        minRating: minRating ?? _minRating,
        maxRating: maxRating ?? _maxRating,
        isOpen: isOpen ?? _filterOpen,
        limit: 20,
        lastDocument: _lastDocument,
        searchQuery: searchQuery?.isNotEmpty == true ? searchQuery : null,
      );
      
      _restaurants = restaurants;
      _lastDocument = restaurants.isNotEmpty 
          ? restaurants.last.docs.last 
          : null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching restaurants: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Load more restaurants (pagination)
  Future<void> loadMoreRestaurants() async {
    if (_isLoading || _lastDocument == null) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final moreRestaurants = await FirestoreService.getRestaurants(
        cuisine: _selectedCuisine,
        category: _selectedCategory,
        minRating: _minRating,
        maxRating: _maxRating,
        isOpen: _filterOpen,
        limit: 20,
        lastDocument: _lastDocument,
      );
      
      _restaurants.addAll(moreRestaurants);
      _lastDocument = moreRestaurants.isNotEmpty 
          ? moreRestaurants.last.docs.last 
          : null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading more restaurants: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Search restaurants
  Future<void> searchRestaurants(String query) async {
    _searchQuery = query;
    _lastDocument = null;
    await fetchRestaurants(searchQuery: query, resetFilters: true);
  }
  
  // Fetch menu items for restaurant
  Future<void> fetchMenuItems(String restaurantId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final menuItems = await FirestoreService.getMenuItems(restaurantId: restaurantId);
      _menuItems = menuItems;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching menu items: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Fetch user orders
  Future<void> fetchUserOrders(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final orders = await FirestoreService.getUserOrders(userId);
      _orders = orders;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching user orders: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Fetch restaurant reviews
  Future<void> fetchRestaurantReviews(String restaurantId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final reviews = await FirestoreService.getRestaurantReviews(restaurantId);
      _reviews = reviews;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching restaurant reviews: $e');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Real-time listeners
  Stream<List<Restaurant>> watchRestaurants({
    String? cuisine,
    String? category,
    double? minRating,
    double? maxRating,
    bool? isOpen,
  }) {
    return FirestoreService.watchRestaurants(
      cuisine: cuisine ?? _selectedCuisine,
      category: category ?? _selectedCategory,
      minRating: minRating ?? _minRating,
      maxRating: maxRating ?? _maxRating,
      isOpen: isOpen ?? _filterOpen,
    );
  }
  
  Stream<List<Order>> watchUserOrders(String userId) {
    return FirestoreService.watchUserOrders(userId);
  }
  
  // Clear data
  void clearRestaurants() {
    _restaurants.clear();
    _lastDocument = null;
    notifyListeners();
  }
  
  void clearMenuItems() {
    _menuItems.clear();
    notifyListeners();
  }
  
  void clearOrders() {
    _orders.clear();
    notifyListeners();
  }
  
  void clearReviews() {
    _reviews.clear();
    notifyListeners();
  }
  
  // Set filters
  void setCuisineFilter(String? cuisine) {
    _selectedCuisine = cuisine;
    notifyListeners();
  }
  
  void setCategoryFilter(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }
  
  void setRatingFilter(double? min, double? max) {
    _minRating = min;
    _maxRating = max;
    notifyListeners();
  }
  
  void setOpenFilter(bool? isOpen) {
    _filterOpen = isOpen;
    notifyListeners();
  }
  
  // Get restaurant by ID
  Future<Restaurant?> getRestaurant(String restaurantId) async {
    return FirestoreService.getRestaurant(restaurantId);
  }
  
  // Get restaurant analytics
  Future<Map<String, dynamic>> getRestaurantAnalytics(String restaurantId) async {
    return FirestoreService.getRestaurantAnalytics(restaurantId);
  }
}
