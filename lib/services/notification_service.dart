import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../services/firebase_service.dart';
import '../utils/offline_manager.dart';

/// Push notification service for order updates, promotions, and delivery tracking
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  /// Initialize push notifications
  Future<void> initialize() async {
    // Request permission for push notifications
    await _requestPermission();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Configure Firebase messaging
    await _configureFirebaseMessaging();

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    if (token != null && FirebaseService.currentUserId != null) {
      await _saveTokenToFirestore(token);
    }

    if (kDebugMode) {
      print('✅ Notification service initialized');
    }
  }

  /// Request permission for notifications
  Future<void> _requestPermission() async {
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (kDebugMode) {
      print('✅ Notification permission status: ${settings.authorizationStatus}');
    }
  }

  /// Initialize local notifications for when app is in foreground
  Future<void> _initializeLocalNotifications() async {
    final androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosSettings = DarwinInitializationSettings();

    final settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// Configure Firebase messaging handlers
  Future<void> _configureFirebaseMessaging() async {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Handle messages when app is terminated
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessageStatic);
  }

  /// Handle foreground messages (app is open)
  void _handleForegroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      print('📱 Foreground message: ${message.notification?.title}');
    }

    // Show local notification
    _showLocalNotification(
      title: message.notification?.title ?? 'Laqily',
      body: message.notification?.body ?? 'You have a new notification',
      payload: message.data.toString(),
    );
  }

  /// Handle background messages
  void _handleBackgroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      print('📱 Background message: ${message.notification?.title}');
    }

    // Process the message data
    _processMessageData(message.data);
  }

  /// Static handler for background messages (required by Firebase)
  @pragma('vm:entry-point')
  static Future<void> _handleBackgroundMessageStatic(RemoteMessage message) async {
    // Initialize Firebase if needed
    await FirebaseMessaging.instance.getToken();

    if (kDebugMode) {
      print('📱 Background message (static): ${message.notification?.title}');
    }

    // Process the message data
    NotificationService()._processMessageData(message.data);
  }

  /// Process message data and take appropriate actions
  void _processMessageData(Map<String, dynamic> data) {
    final type = data['type'];
    final orderId = data['orderId'];

    switch (type) {
      case 'order_status':
        _handleOrderStatusUpdate(orderId, data['status'], data['message']);
        break;
      case 'promotion':
        _handlePromotion(data['title'], data['message'], data['promoCode']);
        break;
      case 'delivery_update':
        _handleDeliveryUpdate(orderId, data['message'], data['driverLocation']);
        break;
      default:
        if (kDebugMode) {
          print('📱 Unknown notification type: $type');
        }
    }
  }

  /// Handle order status updates
  void _handleOrderStatusUpdate(String? orderId, String? status, String? message) {
    if (orderId != null && status != null) {
      // Update local order status
      // Notify UI to refresh order details
      // Could trigger navigation to order tracking screen

      _showLocalNotification(
        title: 'Order Update',
        body: message ?? 'Your order #$orderId status: $status',
        payload: 'order:$orderId',
      );
    }
  }

  /// Handle promotional notifications
  void _handlePromotion(String? title, String? message, String? promoCode) {
    _showLocalNotification(
      title: title ?? 'Special Offer',
      body: message ?? 'Check out our latest promotion!',
      payload: 'promo:$promoCode',
    );
  }

  /// Handle delivery updates
  void _handleDeliveryUpdate(String? orderId, String? message, String? driverLocation) {
    _showLocalNotification(
      title: 'Delivery Update',
      body: message ?? 'Your order is on the way!',
      payload: 'delivery:$orderId',
    );

    // Could update delivery tracking with driver location
    if (driverLocation != null) {
      // Update delivery tracking provider
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'laqily_channel',
      'Laqily Notifications',
      channelDescription: 'Order updates and promotions',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    final iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return;

    if (payload.startsWith('order:')) {
      final orderId = payload.substring(6);
      // Navigate to order details screen
      _navigateToOrderDetails(orderId);
    } else if (payload.startsWith('promo:')) {
      final promoCode = payload.substring(6);
      // Navigate to promotions screen or apply promo code
      _navigateToPromotions(promoCode);
    } else if (payload.startsWith('delivery:')) {
      final orderId = payload.substring(9);
      // Navigate to delivery tracking
      _navigateToDeliveryTracking(orderId);
    }
  }

  /// Save FCM token to Firestore for targeted notifications
  Future<void> _saveTokenToFirestore(String token) async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;

      await FirebaseService.setData('userTokens/$userId', {
        'fcmToken': token,
        'platform': defaultTargetPlatform.name,
        'lastUpdated': DateTime.now().toIso8601String(),
      });

      if (kDebugMode) {
        print('✅ FCM token saved to Firestore');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to save FCM token: $e');
      }
    }
  }

  /// Subscribe to topics for targeted notifications
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      if (kDebugMode) {
        print('✅ Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to subscribe to topic: $e');
      }
    }
  }

  /// Unsubscribe from topics
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        print('✅ Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to unsubscribe from topic: $e');
      }
    }
  }

  /// Update user notification preferences
  Future<void> updateNotificationPreferences({
    bool orderUpdates = true,
    bool promotions = true,
    bool deliveryUpdates = true,
  }) async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) return;

      await FirebaseService.setData('userPreferences/$userId/notifications', {
        'orderUpdates': orderUpdates,
        'promotions': promotions,
        'deliveryUpdates': deliveryUpdates,
        'lastUpdated': DateTime.now().toIso8601String(),
      });

      // Subscribe/unsubscribe from topics based on preferences
      if (orderUpdates) {
        await subscribeToTopic('orders');
      } else {
        await unsubscribeFromTopic('orders');
      }

      if (promotions) {
        await subscribeToTopic('promotions');
      } else {
        await unsubscribeFromTopic('promotions');
      }

      if (deliveryUpdates) {
        await subscribeToTopic('delivery');
      } else {
        await unsubscribeFromTopic('delivery');
      }

      if (kDebugMode) {
        print('✅ Notification preferences updated');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to update notification preferences: $e');
      }
    }
  }

  /// Send test notification (for development)
  Future<void> sendTestNotification() async {
    const title = 'Test Notification';
    const body = 'This is a test notification from Laqily';

    await _showLocalNotification(
      title: title,
      body: body,
      payload: 'test',
    );
  }

  /// Navigation helpers (to be implemented by app)
  void _navigateToOrderDetails(String orderId) {
    // TODO: Implement navigation to order details screen
    if (kDebugMode) {
      print('🧭 Navigate to order details: $orderId');
    }
  }

  void _navigateToPromotions(String? promoCode) {
    // TODO: Implement navigation to promotions screen
    if (kDebugMode) {
      print('🧭 Navigate to promotions: $promoCode');
    }
  }

  void _navigateToDeliveryTracking(String orderId) {
    // TODO: Implement navigation to delivery tracking
    if (kDebugMode) {
      print('🧭 Navigate to delivery tracking: $orderId');
    }
  }
}
