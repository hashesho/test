import '../services/firebase_service.dart';
import '../models/user_profile.dart';
import '../models/restaurant.dart';
import '../models/user_address.dart';

class DatabaseSeeder {
  static Future<void> seedAllData() async {
    print('🌱 Starting database seeding...');
    
    try {
      // 1. Seed categories and cuisines
      await _seedCategories();
      await _seedCuisines();
      
      // 2. Seed sample users with different roles
      await _seedUsers();
      
      // 3. Seed restaurants with full data
      await _seedRestaurants();
      
      // 4. Seed menu items
      await _seedMenuItems();
      
      // 5. Seed sample orders
      await _seedOrders();
      
      // 6. Seed reviews with one-per-user constraint
      await _seedReviews();
      
      print('✅ Database seeding completed successfully!');
    } catch (e) {
      print('❌ Database seeding failed: $e');
    }
  }
  
  static Future<void> _seedCategories() async {
    final categories = [
      {
        'id': 'cat1',
        'name': 'Pizza',
        'description': 'Delicious pizzas with various toppings',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cat2',
        'name': 'Burgers',
        'description': 'Juicy burgers and sandwiches',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 2,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cat3',
        'name': 'Sushi',
        'description': 'Fresh Japanese sushi and rolls',
        'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
        'isActive': true,
        'sortOrder': 3,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cat4',
        'name': 'Chinese',
        'description': 'Authentic Chinese cuisine',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 4,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cat5',
        'name': 'Mexican',
        'description': 'Spicy Mexican food and tacos',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 5,
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];
    
    for (final category in categories) {
      await FirebaseService.setData('categories/${category['id']}', category);
    }
    print('✅ Categories seeded');
  }
  
  static Future<void> _seedCuisines() async {
    final cuisines = [
      {
        'id': 'cui1',
        'name': 'Italian',
        'description': 'Traditional Italian food',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 1,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cui2',
        'name': 'American',
        'description': 'Classic American cuisine',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 2,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cui3',
        'name': 'Japanese',
        'description': 'Authentic Japanese dishes',
        'imageUrl': 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
        'isActive': true,
        'sortOrder': 3,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cui4',
        'name': 'Chinese',
        'description': 'Traditional Chinese food',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 4,
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cui5',
        'name': 'Mexican',
        'description': 'Spicy Mexican cuisine',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'isActive': true,
        'sortOrder': 5,
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];
    
    for (final cuisine in cuisines) {
      await FirebaseService.setData('cuisines/${cuisine['id']}', cuisine);
    }
    print('✅ Cuisines seeded');
  }
  
  static Future<void> _seedUsers() async {
    // Customer user
    final customerProfile = UserProfile(
      uid: 'customer123',
      email: 'customer@laqily.com',
      firstName: 'John',
      lastName: 'Doe',
      phoneNumber: '+9631122334455',
      role: UserRole.customer,
      isProfileComplete: true,
      isVerified: true,
      orderHistory: OrderHistory(
        totalOrders: 5,
        totalSpent: 75000,
        favoriteRestaurantId: '1',
        favoriteCuisine: 'Italian',
        averageOrderValue: 15000,
        lastOrderDate: DateTime.now().subtract(const Duration(days: 2)),
        orderFrequency: 'weekly',
        loyaltyPoints: 250,
        membershipLevel: 'silver',
      ),
    );
    
    // Restaurant owner user
    final ownerProfile = UserProfile(
      uid: 'owner123',
      email: 'owner@laqily.com',
      firstName: 'Jane',
      lastName: 'Smith',
      phoneNumber: '+9631122334466',
      role: UserRole.owner,
      isProfileComplete: true,
      isVerified: true,
      ownedRestaurantId: '1',
      restaurantStatus: 'approved',
      businessLicense: 'BL123456',
      taxId: 'TX789012',
      businessAddress: 'Damascus, Syria',
      businessPhone: '+9631122334477',
    );
    
    // Admin user
    final adminProfile = UserProfile(
      uid: 'admin123',
      email: 'admin@laqily.com',
      firstName: 'Admin',
      lastName: 'User',
      phoneNumber: '+9631122334488',
      role: UserRole.admin,
      isProfileComplete: true,
      isVerified: true,
      adminLevel: 'super_admin',
      department: 'system',
      adminPermissions: ['user_management', 'restaurant_approval', 'system_settings'],
    );
    
    // Save users
    await FirebaseService.setData('userProfiles/${customerProfile.uid}', customerProfile.toFirebase());
    await FirebaseService.setData('userProfiles/${ownerProfile.uid}', ownerProfile.toFirebase());
    await FirebaseService.setData('userProfiles/${adminProfile.uid}', adminProfile.toFirebase());
    
    print('✅ Users seeded');
  }
  
  static Future<void> _seedRestaurants() async {
    final restaurants = [
      {
        'id': '1',
        'name': 'Pizza Palace',
        'description': 'Authentic Italian pizza with fresh ingredients',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'coverImage': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'rating': 4.5,
        'deliveryTime': 30,
        'deliveryFee': 2500,
        'cuisine': 'Italian',
        'address': 'Damascus, Syria',
        'isOpen': true,
        'categories': ['Pizza', 'Italian'],
        'facebookUrl': 'https://facebook.com/pizzapalace',
        'instagramUrl': 'https://instagram.com/pizzapalace',
        'phone': '+9631122334466',
        'latitude': 33.5138,
        'longitude': 36.2765,
        
        // Owner management
        'ownerId': 'owner123',
        'ownerIds': ['owner123'],
        'status': 'approved',
        'approvedAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
        'approvedBy': 'admin123',
        
        // Business info
        'businessLicense': 'BL123456',
        'taxId': 'TX789012',
        'businessPhone': '+9631122334477',
        'businessEmail': 'info@pizzapalace.com',
        'website': 'https://pizzapalace.com',
        
        // Operational
        'preparationTime': 20,
        'minimumOrder': 5000,
        'deliveryRadius': 15,
        
        // QR Code
        'qrCodeUrl': 'https://laqily.app/menu/1',
        'qrCodeGenerated': true,
        'qrCodeGeneratedAt': DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
        'qrCodeGeneratedBy': 'admin123',
        
        // Menu info
        'menuUrl': 'https://pizzapalace.com/menu',
        'hasDigitalMenu': true,
        'menuType': 'digital',
        'menuLastUpdated': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        
        // Analytics
        'totalOrders': 150,
        'totalRevenue': 2250000,
        'averageRating': 4.5,
        'popularityScore': 85.5,
        
        'createdAt': DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'name': 'Burger House',
        'description': 'Juicy burgers and crispy fries',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'coverImage': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'rating': 4.3,
        'deliveryTime': 25,
        'deliveryFee': 2000,
        'cuisine': 'American',
        'address': 'Aleppo, Syria',
        'isOpen': true,
        'categories': ['Burgers', 'American'],
        'phone': '+9631122334477',
        'latitude': 36.2012,
        'longitude': 37.1342,
        
        // Owner management
        'ownerId': null, // Available for new owner
        'ownerIds': [],
        'status': 'pending',
        
        // Business info
        'businessPhone': '+9631122334488',
        
        // Operational
        'preparationTime': 15,
        'minimumOrder': 3000,
        'deliveryRadius': 12,
        
        // QR Code
        'qrCodeGenerated': false,
        
        // Menu info
        'hasDigitalMenu': false,
        
        // Analytics
        'totalOrders': 0,
        'totalRevenue': 0.0,
        'averageRating': 0.0,
        'popularityScore': 0.0,
        
        'createdAt': DateTime.now().subtract(const Duration(days: 45)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];
    
    for (final restaurant in restaurants) {
      await FirebaseService.setData('restaurants/${restaurant['id']}', restaurant);
    }
    print('✅ Restaurants seeded');
  }
  
  static Future<void> _seedMenuItems() async {
    final menuItems = [
      // Pizza Palace Menu
      {
        'id': 'pizza1',
        'name': 'Margherita Pizza',
        'description': 'Fresh tomatoes, mozzarella, basil',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'price': 12500,
        'category': 'Pizza',
        'ingredients': ['tomatoes', 'mozzarella', 'basil', 'olive oil'],
        'allergens': ['dairy', 'gluten'],
        'isAvailable': true,
        'isVegetarian': true,
        'isVegan': false,
        'preparationTime': 20,
        'rating': 4.5,
        'reviewCount': 25,
        'restaurantId': '1',
        'variations': [],
        'createdAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'pizza2',
        'name': 'Pepperoni Pizza',
        'description': 'Spicy pepperoni with mozzarella',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'price': 13500,
        'category': 'Pizza',
        'ingredients': ['pepperoni', 'mozzarella', 'tomato sauce', 'olive oil'],
        'allergens': ['dairy', 'gluten', 'pork'],
        'isAvailable': true,
        'isVegetarian': false,
        'isVegan': false,
        'preparationTime': 25,
        'rating': 4.3,
        'reviewCount': 18,
        'restaurantId': '1',
        'variations': [],
        'createdAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      // Burger House Menu (when approved)
      {
        'id': 'burger1',
        'name': 'Classic Beef Burger',
        'description': 'Juicy beef patty with lettuce, tomato, onion',
        'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        'price': 10000,
        'category': 'Burgers',
        'ingredients': ['beef', 'lettuce', 'tomato', 'onion', 'cheese', 'bun'],
        'allergens': ['gluten', 'dairy'],
        'isAvailable': false, // Restaurant not approved yet
        'isVegetarian': false,
        'isVegan': false,
        'preparationTime': 15,
        'rating': 0.0,
        'reviewCount': 0,
        'restaurantId': '2',
        'variations': [],
        'createdAt': DateTime.now().subtract(const Duration(days: 20)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];
    
    for (final item in menuItems) {
      await FirebaseService.setData('menuItems/${item['id']}', item);
    }
    print('✅ Menu items seeded');
  }
  
  static Future<void> _seedOrders() async {
    final orders = [
      {
        'id': 'order1',
        'userId': 'customer123',
        'restaurantId': '1',
        'restaurant': {
          'id': '1',
          'name': 'Pizza Palace',
          'address': 'Damascus, Syria',
        },
        'items': [
          {
            'id': 'item1',
            'foodItem': {
              'id': 'pizza1',
              'name': 'Margherita Pizza',
              'price': 12500,
            },
            'quantity': 1,
            'selectedOptions': [],
            'specialInstructions': 'Extra cheese please',
            'totalPrice': 12500,
          }
        ],
        'subtotal': 12500,
        'deliveryFee': 2500,
        'total': 15000,
        'deliveryAddress': '123 Main St, Damascus, Syria',
        'status': 'delivered',
        'orderDate': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'estimatedDeliveryTime': DateTime.now().subtract(const Duration(days: 2, hours: 1)).toIso8601String(),
        'deliveredAt': DateTime.now().subtract(const Duration(days: 2, hours: 1, minutes: 30)).toIso8601String(),
        'paymentMethod': 'cash',
        'specialInstructions': 'Deliver to main entrance',
        'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'updatedAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      },
    ];
    
    for (final order in orders) {
      await FirebaseService.setData('orders/${order['id']}', order);
    }
    print('✅ Orders seeded');
  }
  
  static Future<void> _seedReviews() async {
    final reviews = [
      {
        'id': 'review1',
        'userId': 'customer123',
        'restaurantId': '1',
        'orderId': 'order1',
        'rating': 5,
        'comment': 'Amazing pizza! Fresh ingredients and fast delivery.',
        'images': [],
        'isVerified': true,
        'hasOrdered': true,
        'reviewDate': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'lastUpdated': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'helpfulCount': 3,
        'reportCount': 0,
        'isHidden': false,
        'moderationStatus': 'approved',
        'editHistory': [],
        'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'updatedAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      },
    ];
    
    for (final review in reviews) {
      await FirebaseService.setData('reviews/${review['id']}', review);
      
      // Create uniqueness constraint record
      await FirebaseService.setData(
        'userRestaurantReviews/${review['userId']}_${review['restaurantId']}',
        {
          'userId': review['userId'],
          'restaurantId': review['restaurantId'],
          'reviewId': review['id'],
          'hasReviewed': true,
          'firstReviewDate': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          'reviewCount': 1,
          'canReview': false,
          'hasOrderedFromRestaurant': true,
          'orderCount': 1,
          'totalSpent': 15000,
          'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          'updatedAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        }
      );
    }
    print('✅ Reviews seeded');
  }
  
  static Future<void> clearAllData() async {
    print('🗑️ Clearing all database data...');
    
    // This would require admin privileges and careful implementation
    // For now, just print the message
    print('⚠️  Data clearing requires admin implementation');
  }
}
