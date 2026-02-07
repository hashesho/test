import 'dart:async';
import '../services/firebase_service.dart';
import '../models/user_profile.dart';
import '../models/user_address.dart';

/// Complete Collections Setup
/// Adds all missing collections for full Laqily functionality
class CompleteCollectionsSetup {
  static const String _databaseName = 'laqily';

  /// Initialize all missing collections
  static Future<void> initializeMissingCollections() async {
    print('🔥 Initializing Missing Collections for Complete Functionality');
    
    try {
      await _createUserAddresses();
      await _createCarts();
      await _createFavorites();
      await _createQrCodeAnalytics();
      await _createAdminLogs();
      await _createSystemSettings();
      
      print('✅ All missing collections initialized successfully!');
    } catch (e) {
      print('❌ Collections initialization failed: $e');
      rethrow;
    }
  }

  /// Create user addresses subcollection
  static Future<void> _createUserAddresses() async {
    print('📍 Creating user addresses...');
    
    final addresses = [
      {
        'id': 'addr_001',
        'userId': 'user_001',
        'street': '123 Main Street',
        'city': 'Beirut',
        'state': 'Beirut',
        'postalCode': '12345',
        'country': 'Lebanon',
        'isDefault': true,
        'coordinates': {
          'latitude': 33.8938,
          'longitude': 35.5018,
        },
        'addressType': 'home',
        'instructions': 'Ring doorbell twice',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'addr_002',
        'userId': 'user_001',
        'street': '456 Work Avenue',
        'city': 'Beirut',
        'state': 'Beirut',
        'postalCode': '67890',
        'country': 'Lebanon',
        'isDefault': false,
        'coordinates': {
          'latitude': 33.8969,
          'longitude': 35.4798,
        },
        'addressType': 'work',
        'instructions': 'Call when arrived',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'addr_003',
        'userId': 'user_002',
        'street': '789 Restaurant Row',
        'city': 'Beirut',
        'state': 'Beirut',
        'postalCode': '11223',
        'country': 'Lebanon',
        'isDefault': true,
        'coordinates': {
          'latitude': 33.9022,
          'longitude': 35.4825,
        },
        'addressType': 'business',
        'instructions': 'Leave at restaurant entrance',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final address in addresses) {
      await FirebaseService.setData(
        'users/${address['userId']}/addresses/${address['id']}', 
        address
      );
    }
    
    print('✅ User addresses created: ${addresses.length}');
  }

  /// Create shopping carts
  static Future<void> _createCarts() async {
    print('🛒 Creating shopping carts...');
    
    final carts = [
      {
        'id': 'cart_001',
        'userId': 'user_001',
        'restaurantId': 'rest_001',
        'items': [
          {
            'itemId': 'item_001',
            'name': 'Tabbouleh',
            'quantity': 2,
            'price': 8.0,
            'variations': {'name': 'Large', 'price': 12.0},
            'customizations': [{'name': 'Extra Feta', 'price': 2.0}],
            'addedAt': DateTime.now().toIso8601String(),
          },
          {
            'itemId': 'item_002',
            'name': 'Mixed Grill',
            'quantity': 1,
            'price': 25.0,
            'addedAt': DateTime.now().subtract(Duration(minutes: 5)).toIso8601String(),
          },
        ],
        'pricing': {
          'subtotal': 34.0,
          'deliveryFee': 5.0,
          'tax': 3.4,
          'total': 39.4,
        },
        'status': 'active',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'expiresAt': DateTime.now().add(Duration(hours: 1)).toIso8601String(),
      },
      {
        'id': 'cart_002',
        'userId': 'user_001',
        'restaurantId': 'rest_002',
        'items': [
          {
            'itemId': 'item_003',
            'name': 'Margherita Pizza',
            'quantity': 1,
            'price': 15.0,
            'variations': {'name': 'Medium (12")', 'price': 15.0},
            'customizations': [{'name': 'Extra Cheese', 'price': 2.0}],
            'addedAt': DateTime.now().toIso8601String(),
          },
        ],
        'pricing': {
          'subtotal': 17.0,
          'deliveryFee': 4.0,
          'tax': 1.7,
          'total': 22.7,
        },
        'status': 'active',
        'createdAt': DateTime.now().subtract(Duration(minutes: 30)).toIso8601String(),
        'updatedAt': DateTime.now().subtract(Duration(minutes: 30)).toIso8601String(),
        'expiresAt': DateTime.now().add(Duration(minutes: 30)).toIso8601String(),
      },
    ];

    for (final cart in carts) {
      await FirebaseService.setData('cart/${cart['id']}', cart);
    }
    
    print('✅ Shopping carts created: ${carts.length}');
  }

  /// Create user favorites
  static Future<void> _createFavorites() async {
    print('❤️ Creating user favorites...');
    
    final favorites = [
      {
        'id': 'fav_001',
        'userId': 'user_001',
        'restaurantId': 'rest_001',
        'type': 'restaurant',
        'addedAt': DateTime.now().subtract(Duration(days: 7)).toIso8601String(),
      },
      {
        'id': 'fav_002',
        'userId': 'user_001',
        'restaurantId': 'rest_002',
        'type': 'restaurant',
        'addedAt': DateTime.now().subtract(Duration(days: 3)).toIso8601String(),
      },
      {
        'id': 'fav_003',
        'userId': 'user_001',
        'itemId': 'item_001',
        'restaurantId': 'rest_001',
        'type': 'menu_item',
        'addedAt': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 'fav_004',
        'userId': 'user_001',
        'itemId': 'item_003',
        'restaurantId': 'rest_002',
        'type': 'menu_item',
        'addedAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final favorite in favorites) {
      await FirebaseService.setData('favorites/${favorite['id']}', favorite);
    }
    
    print('✅ User favorites created: ${favorites.length}');
  }

  /// Create QR code analytics
  static Future<void> _createQrCodeAnalytics() async {
    print('📊 Creating QR code analytics...');
    
    final analytics = [
      {
        'id': 'qr_scan_001',
        'restaurantId': 'rest_001',
        'scanId': 'scan_abc123',
        'userId': 'user_001',
        'scanTime': DateTime.now().subtract(Duration(hours: 2)).toIso8601String(),
        'deviceInfo': {
          'platform': 'web',
          'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          'ipAddress': '192.168.1.100',
        },
        'location': {
          'latitude': 33.8938,
          'longitude': 35.5018,
          'accuracy': 10.0,
        },
        'action': 'menu_view',
        'conversion': {
          'viewed_menu': true,
          'added_to_cart': false,
          'placed_order': false,
        },
      },
      {
        'id': 'qr_scan_002',
        'restaurantId': 'rest_002',
        'scanId': 'scan_def456',
        'userId': null, // Anonymous scan
        'scanTime': DateTime.now().subtract(Duration(hours: 5)).toIso8601String(),
        'deviceInfo': {
          'platform': 'mobile',
          'userAgent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X)',
          'ipAddress': '192.168.1.101',
        },
        'location': {
          'latitude': 33.9022,
          'longitude': 35.4825,
          'accuracy': 15.0,
        },
        'action': 'menu_view',
        'conversion': {
          'viewed_menu': true,
          'added_to_cart': true,
          'placed_order': false,
        },
      },
      {
        'id': 'qr_scan_003',
        'restaurantId': 'rest_001',
        'scanId': 'scan_ghi789',
        'userId': 'user_001',
        'scanTime': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
        'deviceInfo': {
          'platform': 'web',
          'userAgent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)',
          'ipAddress': '192.168.1.102',
        },
        'location': {
          'latitude': 33.8969,
          'longitude': 35.4798,
          'accuracy': 8.0,
        },
        'action': 'order_place',
        'conversion': {
          'viewed_menu': true,
          'added_to_cart': true,
          'placed_order': true,
          'orderId': 'order_001',
        },
      },
    ];

    for (final analytic in analytics) {
      await FirebaseService.setData('qrCodeAnalytics/${analytic['id']}', analytic);
    }
    
    print('✅ QR code analytics created: ${analytics.length}');
  }

  /// Create admin logs
  static Future<void> _createAdminLogs() async {
    print('📝 Creating admin logs...');
    
    final logs = [
      {
        'id': 'log_001',
        'adminId': 'user_003',
        'action': 'restaurant_approve',
        'targetId': 'rest_001',
        'targetType': 'restaurant',
        'details': {
          'restaurantName': 'Lebanese Delight',
          'ownerId': 'user_002',
          'previousStatus': 'pending',
          'newStatus': 'approved',
        },
        'timestamp': DateTime.now().subtract(Duration(days: 2)).toIso8601String(),
        'ipAddress': '192.168.1.200',
        'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      },
      {
        'id': 'log_002',
        'adminId': 'user_003',
        'action': 'review_moderate',
        'targetId': 'review_001',
        'targetType': 'review',
        'details': {
          'reviewId': 'review_001',
          'userId': 'user_001',
          'restaurantId': 'rest_001',
          'rating': 5,
          'previousStatus': 'pending',
          'newStatus': 'approved',
        },
        'timestamp': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
        'ipAddress': '192.168.1.200',
        'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      },
      {
        'id': 'log_003',
        'adminId': 'user_003',
        'action': 'user_suspend',
        'targetId': 'user_001',
        'targetType': 'user',
        'details': {
          'userId': 'user_001',
          'email': 'customer@example.com',
          'reason': 'violating_terms',
          'duration': '7_days',
          'previousStatus': 'active',
          'newStatus': 'suspended',
        },
        'timestamp': DateTime.now().subtract(Duration(hours: 6)).toIso8601String(),
        'ipAddress': '192.168.1.200',
        'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      },
      {
        'id': 'log_004',
        'adminId': 'user_003',
        'action': 'settings_update',
        'targetId': 'app_settings',
        'targetType': 'settings',
        'details': {
          'setting': 'delivery_fee',
          'previousValue': 3.0,
          'newValue': 3.5,
          'reason': 'fuel_cost_increase',
        },
        'timestamp': DateTime.now().subtract(Duration(hours: 2)).toIso8601String(),
        'ipAddress': '192.168.1.200',
        'userAgent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      },
    ];

    for (final log in logs) {
      await FirebaseService.setData('adminLogs/${log['id']}', log);
    }
    
    print('✅ Admin logs created: ${logs.length}');
  }

  /// Create system settings
  static Future<void> _createSystemSettings() async {
    print('⚙️ Creating system settings...');
    
    final settings = {
      'id': 'system_settings',
      'app': {
        'version': '1.0.0',
        'maintenanceMode': false,
        'forceUpdate': false,
        'minSupportedVersion': '1.0.0',
      },
      'delivery': {
        'maxDistance': 10.0,
        'baseFee': 3.5,
        'feePerKm': 0.5,
        'freeDeliveryThreshold': 50.0,
        'estimatedTimeBuffer': 5,
      },
      'orders': {
        'autoAccept': false,
        'preparationTimeBuffer': 5,
        'maxPreparationTime': 60,
        'cancellationWindow': 5, // minutes
        'autoCancelTime': 30, // minutes
      },
      'reviews': {
        'autoApprove': false,
        'minRating': 1,
        'maxRating': 5,
        'requireOrderToReview': true,
        'reviewCooldownDays': 1,
      },
      'notifications': {
        'pushEnabled': true,
        'emailEnabled': true,
        'smsEnabled': false,
        'orderUpdates': true,
        'promotionalOffers': true,
        'restaurantUpdates': true,
      },
      'payments': {
        'acceptedMethods': ['credit_card', 'cash', 'digital_wallet'],
        'tipEnabled': true,
        'tipOptions': [10, 15, 20],
        'serviceFee': 0.02, // 2%
        'taxRate': 0.10, // 10%
      },
      'security': {
        'maxLoginAttempts': 5,
        'lockoutDuration': 15, // minutes
        'passwordMinLength': 8,
        'sessionTimeout': 24, // hours
        'requireEmailVerification': true,
      },
      'analytics': {
        'trackingEnabled': true,
        'dataRetentionDays': 365,
        'anonymizeDataAfter': 90, // days
        'exportEnabled': true,
      },
      'features': {
        'qrCodeMenu': true,
        'realTimeTracking': true,
        'scheduledOrders': true,
        'groupOrders': true,
        'loyaltyProgram': false,
        'giftCards': false,
      },
      'updatedAt': DateTime.now().toIso8601String(),
      'updatedBy': 'user_003', // admin
    };

    await FirebaseService.setData('systemSettings/${settings['id']}', settings);
    
    print('✅ System settings created');
  }

  /// Verify all collections
  static Future<void> verifyAllCollections() async {
    print('🔍 Verifying all collections...');
    
    final collections = [
      'cart',
      'favorites',
      'qrCodeAnalytics',
      'adminLogs',
      'systemSettings',
    ];

    for (final collection in collections) {
      try {
        // Try to get a sample document to verify collection exists
        final result = await FirebaseService.getData('${collection}/sample');
        print('✅ $collection: Accessible');
      } catch (e) {
        print('❌ $collection: Error - $e');
      }
    }
    
    // Check user addresses subcollection
    try {
      final result = await FirebaseService.getData('users/user_001/addresses/sample');
      print('✅ users/{userId}/addresses: Accessible');
    } catch (e) {
      print('❌ users/{userId}/addresses: Error - $e');
    }
    
    print('✅ All collections verification completed!');
  }

  /// Clean up all new collections
  static Future<void> cleanupNewCollections() async {
    print('🧹 Cleaning up new collections...');
    
    final collections = [
      'cart/cart_001',
      'cart/cart_002',
      'favorites/fav_001',
      'favorites/fav_002',
      'favorites/fav_003',
      'favorites/fav_004',
      'qrCodeAnalytics/qr_scan_001',
      'qrCodeAnalytics/qr_scan_002',
      'qrCodeAnalytics/qr_scan_003',
      'adminLogs/log_001',
      'adminLogs/log_002',
      'adminLogs/log_003',
      'adminLogs/log_004',
      'systemSettings/system_settings',
    ];

    for (final document in collections) {
      try {
        await FirebaseService.deleteData(document);
        print('🗑️ Deleted: $document');
      } catch (e) {
        print('❌ Error deleting $document: $e');
      }
    }
    
    // Clean user addresses
    final addresses = [
      'users/user_001/addresses/addr_001',
      'users/user_001/addresses/addr_002',
      'users/user_002/addresses/addr_003',
    ];
    
    for (final address in addresses) {
      try {
        await FirebaseService.deleteData(address);
        print('🗑️ Deleted address: $address');
      } catch (e) {
        print('❌ Error deleting address $address: $e');
      }
    }
    
    print('✅ New collections cleanup completed!');
  }
}
