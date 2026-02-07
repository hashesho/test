import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../services/restaurant_service.dart';

class SampleData {
  static Future<void> addSampleRestaurants() async {
    final restaurants = [
      {
        'id': '1',
        'name': 'Pizza Palace',
        'description': 'Authentic Italian pizza with fresh ingredients',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'rating': 4.5,
        'deliveryTime': '30-40 min',
        'deliveryFee': 2500,
        'phone': '+9631122334466',
        'isPopular': true,
        'cuisine': 'Italian',
        'address': 'Damascus, Syria',
        'isOpen': true,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'name': 'Burger House',
        'description': 'Juicy burgers and crispy fries',
        'imageUrl': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
        'rating': 4.3,
        'deliveryTime': '25-35 min',
        'deliveryFee': 2000,
        'phone': '+9631122334477',
        'isPopular': true,
        'cuisine': 'American',
        'address': 'Aleppo, Syria',
        'isOpen': true,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': '3',
        'name': 'Sushi Master',
        'description': 'Fresh Japanese sushi and rolls',
        'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
        'rating': 4.7,
        'deliveryTime': '35-45 min',
        'deliveryFee': 3000,
        'phone': '+9631122334477',
        'isPopular': true,
        'cuisine': 'Japanese',
        'address': 'Damascus, Syria',
        'isOpen': true,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': '4',
        'name': 'Wok Dragon',
        'description': 'Authentic Chinese cuisine',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'rating': 4.2,
        'deliveryTime': '40-50 min',
        'deliveryFee': 2500,
        'phone': '+9631122334488',
        'isPopular': true,
        'cuisine': 'Chinese',
        'address': 'Homs, Syria',
        'isOpen': true,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': '5',
        'name': 'Taco Fiesta',
        'description': 'Mexican tacos and burritos',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'rating': 4.4,
        'deliveryTime': '30-40 min',
        'deliveryFee': 2000,
        'phone': '+9631122334499',
        'isPopular': true,
        'cuisine': 'Mexican',
        'address': 'Latakia, Syria',
        'isOpen': true,
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final restaurant in restaurants) {
      await FirebaseService.setData(
        'restaurants/${restaurant['id']}',
        restaurant,
      );
      
      // Add menu items for each restaurant
      await _addMenuItems(restaurant['id']);
    }
  }

  static Future<void> _addMenuItems(String restaurantId) async {
    final menuItems = _getMenuItemsForRestaurant(restaurantId);
    
    for (final item in menuItems) {
      await FirebaseService.setData(
        'restaurants/$restaurantId/menuItems/${item['id']}',
        item,
      );
    }
  }

  static List<Map<String, dynamic>> _getMenuItemsForRestaurant(String restaurantId) {
    switch (restaurantId) {
      case '1': // Pizza Palace
        return [
          {
            'id': 'pizza1',
            'name': 'Margherita Pizza',
            'description': 'Fresh tomatoes, mozzarella, basil',
            'price': 12500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Pizza',
            'isAvailable': true,
            'prepTime': '20 min',
            'rating': 4.5,
          },
          {
            'id': 'pizza2',
            'name': 'Pepperoni Pizza',
            'description': 'Spicy pepperoni with mozzarella',
            'price': 13500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Pizza',
            'isAvailable': true,
            'prepTime': '25 min',
            'rating': 4.3,
          },
          {
            'id': 'pizza3',
            'name': 'Quattro Stagioni',
            'description': 'Four cheeses: tomato, mozzarella, gorgonzola, parmesan',
            'price': 15500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Pizza',
            'isAvailable': true,
            'prepTime': '30 min',
            'rating': 4.7,
          },
        ];
      case '2': // Burger House
        return [
          {
            'id': 'burger1',
            'name': 'Classic Beef Burger',
            'description': 'Juicy beef patty with lettuce, tomato, onion',
            'price': 8800,
            'imageUrl': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
            'category': 'Burger',
            'isAvailable': true,
            'prepTime': '15 min',
            'rating': 4.3,
          },
          {
            'id': 'burger2',
            'name': 'Cheese Burger',
            'description': 'Double cheese patty with special sauce',
            'price': 9500,
            'imageUrl': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
            'category': 'Burger',
            'isAvailable': true,
            'prepTime': '18 min',
            'rating': 4.4,
          },
          {
            'id': 'burger3',
            'name': 'Veggie Burger',
            'description': 'Plant-based patty with fresh vegetables',
            'price': 8200,
            'imageUrl': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
            'category': 'Burger',
            'isAvailable': true,
            'prepTime': '12 min',
            'rating': 4.6,
          },
        ];
      case '3': // Sushi Master
        return [
          {
            'id': 'sushi1',
            'name': 'California Roll',
            'description': 'Crab, avocado, cucumber',
            'price': 16800,
            'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
            'category': 'Sushi',
            'isAvailable': true,
            'prepTime': '25 min',
            'rating': 4.7,
          },
          {
            'id': 'sushi2',
            'name': 'Tuna Roll',
            'description': 'Fresh tuna with spicy mayo',
            'price': 14500,
            'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
            'category': 'Sushi',
            'isAvailable': true,
            'prepTime': '20 min',
            'rating': 4.8,
          },
          {
            'id': 'sushi3',
            'name': 'Salmon Roll',
            'description': 'Smoked salmon with cream cheese',
            'price': 18200,
            'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
            'category': 'Sushi',
            'isAvailable': true,
            'prepTime': '22 min',
            'rating': 4.9,
          },
        ];
      case '4': // Wok Dragon
        return [
          {
            'id': 'chinese1',
            'name': 'Sweet and Sour Soup',
            'description': 'Traditional Chinese soup with vegetables',
            'price': 6800,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Soup',
            'isAvailable': true,
            'prepTime': '15 min',
            'rating': 4.2,
          },
          {
            'id': 'chinese2',
            'name': 'Kung Pao Chicken',
            'description': 'Crispy chicken with special sauce',
            'price': 9200,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Main Course',
            'isAvailable': true,
            'prepTime': '20 min',
            'rating': 4.3,
          },
          {
            'id': 'chinese3',
            'name': 'Fried Rice',
            'description': 'Stir-fried rice with vegetables and egg',
            'price': 7500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Side Dish',
            'isAvailable': true,
            'prepTime': '18 min',
            'rating': 4.1,
          },
          {
            'id': 'chinese4',
            'name': 'Spring Rolls',
            'description': 'Fresh vegetable rolls with dipping sauce',
            'price': 8800,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Appetizer',
            'isAvailable': true,
            'prepTime': '12 min',
            'rating': 4.4,
          },
          {
            'id': 'chinese5',
            'name': 'Dumplings',
            'description': 'Steamed dumplings with various fillings',
            'price': 9500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Main Course',
            'isAvailable': true,
            'prepTime': '25 min',
            'rating': 4.5,
          },
        ];
      case '5': // Taco Fiesta
        return [
          {
            'id': 'taco1',
            'name': 'Beef Taco',
            'description': 'Seasoned beef with fresh salsa',
            'price': 6500,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Taco',
            'isAvailable': true,
            'prepTime': '10 min',
            'rating': 4.4,
          },
          {
            'id': 'taco2',
            'name': 'Chicken Taco',
            'description': 'Grilled chicken with avocado and lime',
            'price': 7200,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Taco',
            'isAvailable': true,
            'prepTime': '12 min',
            'rating': 4.2,
          },
          {
            'id': 'taco3',
            'name': 'Veggie Taco',
            'description': 'Black beans and vegetables',
            'price': 5800,
            'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
            'category': 'Taco',
            'isAvailable': true,
            'prepTime': '8 min',
            'rating': 4.6,
          },
        ];
      default:
        return [];
    }
  }
}
