import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/firebase_service.dart';
import '../utils/app_exceptions.dart';
import '../services/notification_service.dart';

/// Order tracking service with real-time updates and GPS tracking
class OrderTrackingService {
  static final OrderTrackingService _instance = OrderTrackingService._internal();
  factory OrderTrackingService() => _instance;
  OrderTrackingService._internal();

  final Map<String, StreamSubscription> _activeSubscriptions = {};
  final Map<String, OrderTrackingData> _trackingCache = {};

  /// Start tracking an order
  Future<void> startTracking(String orderId) async {
    try {
      // Check if already tracking
      if (_activeSubscriptions.containsKey(orderId)) {
        return;
      }

      // Create a stream subscription for real-time updates
      final subscription = _createOrderTrackingStream(orderId);
      _activeSubscriptions[orderId] = subscription;

      if (kDebugMode) {
        print('🚚 Started tracking order: $orderId');
      }
    } catch (e) {
      throw AppException.unknown('Failed to start order tracking', originalError: e);
    }
  }

  /// Stop tracking an order
  Future<void> stopTracking(String orderId) async {
    final subscription = _activeSubscriptions.remove(orderId);
    if (subscription != null) {
      await subscription.cancel();
      _trackingCache.remove(orderId);

      if (kDebugMode) {
        print('🛑 Stopped tracking order: $orderId');
      }
    }
  }

  /// Get current tracking data for an order
  OrderTrackingData? getTrackingData(String orderId) {
    return _trackingCache[orderId];
  }

  /// Get real-time tracking stream for an order
  Stream<OrderTrackingData> getTrackingStream(String orderId) {
    return Stream.periodic(const Duration(seconds: 5), (_) async {
      return await _fetchTrackingData(orderId);
    }).asyncMap((future) => future);
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus, {
    String? message,
    String? driverId,
    String? driverName,
    String? driverPhone,
    double? driverLat,
    double? driverLng,
  }) async {
    try {
      final updateData = {
        'status': newStatus.name,
        'statusMessage': message ?? _getDefaultStatusMessage(newStatus),
        'lastUpdated': DateTime.now().toIso8601String(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      // Add driver information if provided
      if (driverId != null) updateData['driverId'] = driverId;
      if (driverName != null) updateData['driverName'] = driverName;
      if (driverPhone != null) updateData['driverPhone'] = driverPhone;

      // Add location if provided
      if (driverLat != null && driverLng != null) {
        updateData['driverLocation'] = {
          'latitude': driverLat,
          'longitude': driverLng,
          'timestamp': DateTime.now().toIso8601String(),
        };
      }

      await FirebaseService.updateData('orders/$orderId/tracking', updateData);

      // Send notification to customer
      await _sendStatusNotification(orderId, newStatus, message);

      if (kDebugMode) {
        print('📦 Updated order $orderId status to: ${newStatus.name}');
      }
    } catch (e) {
      throw AppException.firestore('Failed to update order status', originalError: e);
    }
  }

  /// Update driver location
  Future<void> updateDriverLocation(String orderId, double latitude, double longitude) async {
    try {
      final locationData = {
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      await FirebaseService.updateData('orders/$orderId/driverLocation', locationData);

      // Update cache
      final trackingData = _trackingCache[orderId];
      if (trackingData != null) {
        trackingData.driverLocation = DriverLocation(
          latitude: latitude,
          longitude: longitude,
          timestamp: DateTime.now(),
        );
      }

      if (kDebugMode) {
        print('📍 Updated driver location for order $orderId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to update driver location: $e');
      }
    }
  }

  /// Get estimated delivery time
  Future<DateTime?> getEstimatedDeliveryTime(String orderId) async {
    try {
      final trackingData = await _fetchTrackingData(orderId);
      return trackingData.estimatedDeliveryTime;
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between driver and delivery address
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);

    final a = (dLat / 2).sin() * (dLat / 2).sin() +
              (lat1 * (pi / 180)).cos() * (lat2 * (pi / 180)).cos() *
              (dLng / 2).sin() * (dLng / 2).sin();

    final c = 2 * a.atan2(sqrt(1 - a));
    return earthRadius * c;
  }

  /// Get order timeline
  Future<List<OrderTimelineEvent>> getOrderTimeline(String orderId) async {
    try {
      final data = await FirebaseService.getData('orders/$orderId/timeline');
      if (data == null) return [];

      final events = data['events'] as List?;
      if (events == null) return [];

      return events.map((event) => OrderTimelineEvent.fromJson(event)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Add event to order timeline
  Future<void> addTimelineEvent(String orderId, OrderStatus status, String message) async {
    try {
      final event = OrderTimelineEvent(
        status: status,
        message: message,
        timestamp: DateTime.now(),
      );

      final timelineData = await FirebaseService.getData('orders/$orderId/timeline');
      final events = (timelineData?['events'] as List?) ?? [];

      events.add(event.toJson());

      await FirebaseService.setData('orders/$orderId/timeline', {
        'events': events,
        'lastUpdated': DateTime.now().toIso8601String(),
      });

      if (kDebugMode) {
        print('📝 Added timeline event for order $orderId: ${status.name}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to add timeline event: $e');
      }
    }
  }

  /// Create order tracking stream
  StreamSubscription<OrderTrackingData> _createOrderTrackingStream(String orderId) {
    return getTrackingStream(orderId).listen(
      (data) {
        _trackingCache[orderId] = data;
        // Notify listeners about tracking updates
        _notifyTrackingUpdate(orderId, data);
      },
      onError: (error) {
        if (kDebugMode) {
          print('❌ Tracking stream error for order $orderId: $error');
        }
      },
    );
  }

  /// Fetch tracking data from Firebase
  Future<OrderTrackingData> _fetchTrackingData(String orderId) async {
    try {
      final data = await FirebaseService.getData('orders/$orderId/tracking');
      if (data == null) {
        throw Exception('Order tracking data not found');
      }

      return OrderTrackingData.fromJson(data);
    } catch (e) {
      throw AppException.firestore('Failed to fetch tracking data', originalError: e);
    }
  }

  /// Send status notification to customer
  Future<void> _sendStatusNotification(String orderId, OrderStatus status, String? message) async {
    try {
      final notificationService = NotificationService();
      final notificationMessage = message ?? _getDefaultStatusMessage(status);

      // This would typically be handled by a backend service
      // For now, we'll just log it
      if (kDebugMode) {
        print('📱 Would send notification: Order $orderId - $notificationMessage');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to send status notification: $e');
      }
    }
  }

  /// Get default status message
  String _getDefaultStatusMessage(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return 'Your order has been confirmed and is being prepared!';
      case OrderStatus.preparing:
        return 'Your order is being prepared by the restaurant.';
      case OrderStatus.ready:
        return 'Your order is ready and waiting for pickup!';
      case OrderStatus.pickedUp:
        return 'Your order has been picked up by the delivery driver.';
      case OrderStatus.outForDelivery:
        return 'Your order is out for delivery!';
      case OrderStatus.delivered:
        return 'Your order has been delivered successfully!';
      case OrderStatus.cancelled:
        return 'Your order has been cancelled.';
      default:
        return 'Order status updated.';
    }
  }

  /// Notify about tracking updates (to be implemented by UI)
  void _notifyTrackingUpdate(String orderId, OrderTrackingData data) {
    // This would typically notify a provider or stream
    if (kDebugMode) {
      print('🔄 Tracking update for order $orderId: ${data.status.name}');
    }
  }

  /// Clean up all active subscriptions
  Future<void> dispose() async {
    for (final subscription in _activeSubscriptions.values) {
      await subscription.cancel();
    }
    _activeSubscriptions.clear();
    _trackingCache.clear();

    if (kDebugMode) {
      print('🧹 Order tracking service disposed');
    }
  }

  double _degreesToRadians(double degrees) => degrees * pi / 180;
}

/// Order tracking data model
class OrderTrackingData {
  final String orderId;
  final OrderStatus status;
  final String statusMessage;
  final DateTime lastUpdated;
  final DateTime? estimatedDeliveryTime;
  final DriverInfo? driverInfo;
  final DriverLocation? driverLocation;
  final double? progress; // 0.0 to 1.0

  OrderTrackingData({
    required this.orderId,
    required this.status,
    required this.statusMessage,
    required this.lastUpdated,
    this.estimatedDeliveryTime,
    this.driverInfo,
    this.driverLocation,
    this.progress,
  });

  factory OrderTrackingData.fromJson(Map<String, dynamic> json) {
    return OrderTrackingData(
      orderId: json['orderId'] ?? '',
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      statusMessage: json['statusMessage'] ?? '',
      lastUpdated: DateTime.tryParse(json['lastUpdated'] ?? '') ?? DateTime.now(),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.tryParse(json['estimatedDeliveryTime'])
          : null,
      driverInfo: json['driverId'] != null ? DriverInfo(
        id: json['driverId'],
        name: json['driverName'],
        phone: json['driverPhone'],
      ) : null,
      driverLocation: json['driverLocation'] != null ? DriverLocation(
        latitude: json['driverLocation']['latitude']?.toDouble(),
        longitude: json['driverLocation']['longitude']?.toDouble(),
        timestamp: DateTime.tryParse(json['driverLocation']['timestamp'] ?? ''),
      ) : null,
      progress: json['progress']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'status': status.name,
      'statusMessage': statusMessage,
      'lastUpdated': lastUpdated.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'driverId': driverInfo?.id,
      'driverName': driverInfo?.name,
      'driverPhone': driverInfo?.phone,
      'driverLocation': driverLocation != null ? {
        'latitude': driverLocation!.latitude,
        'longitude': driverLocation!.longitude,
        'timestamp': driverLocation!.timestamp.toIso8601String(),
      } : null,
      'progress': progress,
    };
  }
}

/// Driver information
class DriverInfo {
  final String id;
  final String? name;
  final String? phone;

  DriverInfo({
    required this.id,
    this.name,
    this.phone,
  });
}

/// Driver location data
class DriverLocation {
  final double? latitude;
  final double? longitude;
  final DateTime? timestamp;

  DriverLocation({
    this.latitude,
    this.longitude,
    this.timestamp,
  });
}

/// Order timeline event
class OrderTimelineEvent {
  final OrderStatus status;
  final String message;
  final DateTime timestamp;

  OrderTimelineEvent({
    required this.status,
    required this.message,
    required this.timestamp,
  });

  factory OrderTimelineEvent.fromJson(Map<String, dynamic> json) {
    return OrderTimelineEvent(
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      message: json['message'] ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Order status enum
enum OrderStatus {
  pending,
  confirmed,
  preparing,
  ready,
  pickedUp,
  outForDelivery,
  delivered,
  cancelled,
}
