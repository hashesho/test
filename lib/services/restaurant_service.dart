import 'package:flutter/foundation.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';

class RestaurantService {
  static final List<Restaurant> _allRestaurants = [
    Restaurant(
      id: '1',
      name: 'Pizza Palace',
      description: 'Authentic Italian pizza with fresh ingredients',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.8,
      deliveryTime: 30,
      deliveryFee: 2.99,
      cuisine: 'Italian',
      address: '123 Main St, Al-Hasakah',
      isOpen: true,
      categories: ['Pizza', 'Italian'],
      facebookUrl: 'https://facebook.com/pizzapalace',
      instagramUrl: 'https://instagram.com/pizzapalace',
      phone: '+9631122334455',
      latitude: 36.5046,
      longitude: 40.7465,
    ),
    Restaurant(
      id: '2',
      name: 'Burger House',
      description: 'Gourmet burgers and fries',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      coverImage: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
      rating: 4.6,
      deliveryTime: 25,
      deliveryFee: 1.99,
      cuisine: 'American',
      address: '456 Oak Ave, Al-Hasakah',
      isOpen: true,
      categories: ['Burger', 'American'],
      facebookUrl: 'https://facebook.com/burgerhouse',
      instagramUrl: 'https://instagram.com/burgerhouse',
      phone: '+9631122334466',
      latitude: 36.5123,
      longitude: 40.7542,
    ),
    Restaurant(
      id: '3',
      name: 'Sushi Master',
      description: 'Fresh Japanese sushi and rolls',
      imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
      coverImage: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
      rating: 4.9,
      deliveryTime: 40,
      deliveryFee: 3.99,
      cuisine: 'Japanese',
      address: '789 Pine St, Al-Hasakah',
      isOpen: true,
      categories: ['Sushi', 'Japanese'],
      facebookUrl: 'https://facebook.com/sushimaster',
      instagramUrl: 'https://instagram.com/sushimaster',
      phone: '+9631122334477',
      latitude: 36.4987,
      longitude: 40.7398,
    ),
    Restaurant(
      id: '4',
      name: 'Taco Fiesta',
      description: 'Authentic Mexican tacos and burritos',
      imageUrl: 'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?w=400',
      coverImage: 'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?w=800',
      rating: 4.5,
      deliveryTime: 35,
      deliveryFee: 2.49,
      cuisine: 'Mexican',
      address: '321 Elm St, Al-Hasakah',
      isOpen: true,
      categories: ['Mexican', 'Tacos'],
      facebookUrl: 'https://facebook.com/tacofiesta',
      instagramUrl: 'https://instagram.com/tacofiesta',
      phone: '+9631122334488',
      latitude: 36.5201,
      longitude: 40.7612,
    ),
    Restaurant(
      id: '5',
      name: 'Pasta Paradise',
      description: 'Traditional Italian pasta dishes',
      imageUrl: 'https://images.unsplash.com/photo-1563379091339-03246963d290?w=400',
      coverImage: 'https://images.unsplash.com/photo-1563379091339-03246963d290?w=800',
      rating: 4.7,
      deliveryTime: 30,
      deliveryFee: 2.99,
      cuisine: 'Italian',
      address: '555 Maple Ave, Al-Hasakah',
      isOpen: true,
      categories: ['Pasta', 'Italian'],
      facebookUrl: 'https://facebook.com/pastaparadise',
      instagramUrl: 'https://instagram.com/pastaparadise',
      phone: '+9631122334499',
      latitude: 36.4856,
      longitude: 40.7273,
    ),
    Restaurant(
      id: '6',
      name: 'BBQ Brothers',
      description: 'Smoky barbecue and grilled meats',
      imageUrl: 'https://images.unsplash.com/photo-1529692236671-f1f6cf9683ba?w=400',
      coverImage: 'https://images.unsplash.com/photo-1529692236671-f1f6cf9683ba?w=800',
      rating: 4.4,
      deliveryTime: 45,
      deliveryFee: 3.49,
      cuisine: 'American',
      address: '777 Cedar Rd, Al-Hasakah',
      isOpen: true,
      categories: ['BBQ', 'American'],
      facebookUrl: 'https://facebook.com/bbqbrothers',
      instagramUrl: 'https://instagram.com/bbqbrothers',
      phone: '+9631122334400',
      latitude: 36.5345,
      longitude: 40.7756,
    ),
    Restaurant(
      id: '7',
      name: 'Curry House',
      description: 'Authentic Indian curries and tandoori',
      imageUrl: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=400',
      coverImage: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=800',
      rating: 4.6,
      deliveryTime: 40,
      deliveryFee: 2.99,
      cuisine: 'Indian',
      address: '999 Birch St, Al-Hasakah',
      isOpen: true,
      categories: ['Indian', 'Curry'],
      facebookUrl: 'https://facebook.com/curryhouse',
      instagramUrl: 'https://instagram.com/curryhouse',
      phone: '+9631122334411',
      latitude: 36.4723,
      longitude: 40.7145,
    ),
    Restaurant(
      id: '8',
      name: 'Noodle Bowl',
      description: 'Asian noodles and stir-fry dishes',
      imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400',
      coverImage: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800',
      rating: 4.3,
      deliveryTime: 30,
      deliveryFee: 2.49,
      cuisine: 'Asian',
      address: '246 Walnut Ave, Al-Hasakah',
      isOpen: true,
      categories: ['Noodles', 'Asian'],
      facebookUrl: 'https://facebook.com/noodlebowl',
      instagramUrl: 'https://instagram.com/noodlebowl',
      phone: '+9631122334422',
      latitude: 36.5456,
      longitude: 40.7867,
    ),
    Restaurant(
      id: '9',
      name: 'Salad Garden',
      description: 'Fresh salads and healthy bowls',
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
      coverImage: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800',
      rating: 4.5,
      deliveryTime: 20,
      deliveryFee: 1.99,
      cuisine: 'Healthy',
      address: '135 Spruce St, Al-Hasakah',
      isOpen: true,
      categories: ['Salad', 'Healthy'],
      facebookUrl: 'https://facebook.com/saladgarden',
      instagramUrl: 'https://instagram.com/saladgarden',
      phone: '+9631122334433',
      latitude: 36.4598,
      longitude: 40.7023,
    ),
    Restaurant(
      id: '10',
      name: 'Dessert Heaven',
      description: 'Cakes, pastries, and sweet treats',
      imageUrl: 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400',
      coverImage: 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=800',
      rating: 4.8,
      deliveryTime: 25,
      deliveryFee: 2.49,
      cuisine: 'Desserts',
      address: '468 Cherry Ave, Al-Hasakah',
      isOpen: true,
      categories: ['Desserts', 'Bakery'],
      facebookUrl: 'https://facebook.com/dessertheaven',
      instagramUrl: 'https://instagram.com/dessertheaven',
      phone: '+9631122334444',
      latitude: 36.5567,
      longitude: 40.7978,
    ),
    Restaurant(
      id: '11',
      name: 'Seafood Market',
      description: 'Fresh seafood and ocean delicacies',
      imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
      coverImage: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
      rating: 4.7,
      deliveryTime: 50,
      deliveryFee: 4.99,
      cuisine: 'Seafood',
      address: '792 Ocean Dr, Al-Hasakah',
      isOpen: true,
      categories: ['Seafood', 'Fish'],
      facebookUrl: 'https://facebook.com/seafoodmarket',
      instagramUrl: 'https://instagram.com/seafoodmarket',
      phone: '+9631122334455',
      latitude: 36.4478,
      longitude: 40.6901,
    ),
    Restaurant(
      id: '12',
      name: 'Breakfast Club',
      description: 'All-day breakfast and brunch favorites',
      imageUrl: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400',
      coverImage: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=800',
      rating: 4.4,
      deliveryTime: 25,
      deliveryFee: 2.49,
      cuisine: 'Breakfast',
      address: '313 Morning St, Al-Hasakah',
      isOpen: true,
      categories: ['Breakfast', 'Brunch'],
      facebookUrl: 'https://facebook.com/breakfastclub',
      instagramUrl: 'https://instagram.com/breakfastclub',
      phone: '+9631122334466',
      latitude: 36.5234,
      longitude: 40.7545,
    ),
  ];

  static final Map<String, List<FoodItem>> _restaurantMenus = {
    '1': [ // Pizza Palace
      FoodItem(
        id: '1-1',
        name: 'Margherita Pizza',
        description: 'Fresh tomatoes, mozzarella, basil',
        imageUrl: 'https://images.unsplash.com/photo-1593560708920-61dd98c46a4e?w=800',
        price: 12.99,
        category: 'Pizza',
        ingredients: ['Tomatoes', 'Mozzarella', 'Basil', 'Dough'],
        allergens: ['Gluten', 'Dairy'],
        isAvailable: true,
        isVegetarian: true,
        isVegan: false,
        isGlutenFree: false,
        preparationTime: 20,
        rating: 4.5,
        reviewCount: 156,
        variations: [],
      ),
      FoodItem(
        id: '1-2',
        name: 'Pepperoni Pizza',
        description: 'Pepperoni, mozzarella, tomato sauce',
        imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
        price: 37475,
        category: 'Pizza',
        ingredients: ['Pepperoni', 'Mozzarella', 'Tomato Sauce', 'Dough'],
        allergens: ['Dairy', 'Gluten'],
        isAvailable: true,
        isVegetarian: false,
        isVegan: false,
        isGlutenFree: false,
        preparationTime: 20,
        rating: 4.7,
        reviewCount: 203,
        variations: [],
      ),
      FoodItem(
        id: '1-3',
        name: 'Caesar Salad',
        description: 'Romaine lettuce, parmesan, croutons',
        imageUrl: 'https://images.unsplash.com/photo-1550304963-5e7f4b8c5c0e?w=400',
        price: 22475,
        category: 'Salads',
        ingredients: ['Romaine Lettuce', 'Parmesan', 'Croutons', 'Caesar Dressing'],
        allergens: ['Dairy', 'Eggs', 'Fish'],
        isAvailable: true,
        isVegetarian: true,
        isVegan: false,
        isGlutenFree: false,
        preparationTime: 18,
        rating: 4.5,
        reviewCount: 89,
        variations: [],
      ),
    ],
    '2': [ // Burger House
      FoodItem(
        id: '2-1',
        name: 'Classic Burger',
        description: 'Beef patty, lettuce, tomato, onion',
        imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
        price: 27475,
        category: 'Burgers',
        ingredients: ['Beef', 'Lettuce', 'Tomato', 'Onion', 'Bun'],
        allergens: ['Gluten', 'Eggs'],
        isAvailable: true,
        isVegetarian: false,
        isVegan: false,
        isGlutenFree: false,
        preparationTime: 15,
        rating: 4.6,
        reviewCount: 234,
        variations: [],
      ),
      FoodItem(
        id: '2-2',
        name: 'Cheeseburger',
        description: 'Beef patty, cheese, lettuce, tomato',
        imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
        price: 29975,
        category: 'Burgers',
        ingredients: ['Beef', 'Cheese', 'Lettuce', 'Tomato', 'Bun'],
        allergens: ['Dairy', 'Gluten', 'Eggs'],
        isAvailable: true,
        isVegetarian: false,
        isVegan: false,
        isGlutenFree: false,
        preparationTime: 15,
        rating: 4.7,
        reviewCount: 189,
        variations: [],
      ),
    ],
  };

  static Future<List<Restaurant>> getRestaurants({
    int page = 0,
    int pageSize = 6,
    String? category,
    String? searchQuery,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    List<Restaurant> filteredRestaurants = List.from(_allRestaurants);
    
    // Apply category filter
    if (category != null && category != 'All') {
      filteredRestaurants = filteredRestaurants
          .where((restaurant) => restaurant.categories.contains(category))
          .toList();
    }
    
    // Apply search filter
    if (searchQuery != null && searchQuery.isNotEmpty) {
      filteredRestaurants = filteredRestaurants
          .where((restaurant) => restaurant.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                               restaurant.cuisine.toLowerCase().contains(searchQuery.toLowerCase()) ||
                               restaurant.description.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    
    // Apply pagination
    final startIndex = page * pageSize;
    final endIndex = (startIndex + pageSize).clamp(0, filteredRestaurants.length);
    
    if (startIndex >= filteredRestaurants.length) {
      return [];
    }
    
    return filteredRestaurants.sublist(startIndex, endIndex);
  }

  static Future<List<FoodItem>> getMenuItems({
    required String restaurantId,
    int page = 0,
    int pageSize = 8,
    String? category,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));
    
    List<FoodItem> allItems = _restaurantMenus[restaurantId] ?? [];
    
    // Apply category filter
    if (category != null && category != 'All') {
      allItems = allItems.where((item) => item.category == category).toList();
    }
    
    // Apply pagination
    final startIndex = page * pageSize;
    final endIndex = (startIndex + pageSize).clamp(0, allItems.length);
    
    if (startIndex >= allItems.length) {
      return [];
    }
    
    return allItems.sublist(startIndex, endIndex);
  }

  static Future<Restaurant?> getRestaurantById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _allRestaurants.firstWhere((restaurant) => restaurant.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<String> getCategories() {
    final Set<String> categories = <String>{};
    for (final restaurant in _allRestaurants) {
      categories.addAll(restaurant.categories);
    }
    return categories.toList()..sort();
  }
}
