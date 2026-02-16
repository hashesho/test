import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uni_links/uni_links.dart';
import '../models/restaurant.dart';
import '../services/restaurant_service.dart';

class QRScannerService {
  static final QRScannerService _instance = QRScannerService._internal();
  factory QRScannerService() => _instance;
  QRScannerService._internal();

  // Restaurant domain patterns for URL matching
  static const Map<String, String> _restaurantDomains = {
    'pizzaplace.com': '1',
    'burgerhouse.com': '2', 
    'sushimaster.com': '3',
    'wokdragon.com': '4',
    'tacofiesta.com': '5',
    'restaurant.com': '1', // Default fallback
  };

  // Stream subscription for deep links
  StreamSubscription? _sub;

  // Initialize deep link listener
  void initializeDeepLinkListener(Function(String) onDeepLinkReceived) {
    // Listen for deep links when app is already running
    _sub = linkStream.listen((String? link) {
      if (link != null) {
        onDeepLinkReceived(link);
      }
    }, onError: (err) {
      if (kDebugMode) print('Error listening to deep links: $err');
    });

    // Check for deep links that opened the app from cold start
    _checkInitialDeepLink(onDeepLinkReceived);
  }

  // Check for initial deep link when app starts
  Future<void> _checkInitialDeepLink(Function(String) onDeepLinkReceived) async {
    try {
      final initialLink = await getInitialLink();
      if (initialLink != null) {
        onDeepLinkReceived(initialLink);
      }
    } catch (e) {
      if (kDebugMode) print('Error getting initial link: $e');
    }
  }

  // Parse QR code content and determine action
  Future<QRScanResult> parseQRContent(String qrContent) async {
    try {
      // Clean and validate QR content
      if (qrContent.trim().isEmpty) {
        return QRScanResult(
          type: QRScanType.unknown,
          content: qrContent,
          action: QRScanAction.showUnsupportedMessage,
        );
      }
      
      final cleanContent = qrContent.trim();
      
      // Check if it's a URL
      if (_isValidUrl(cleanContent)) {
        try {
          final restaurantId = _extractRestaurantId(cleanContent);
          
          if (restaurantId != null) {
            // It's a restaurant URL
            try {
              final restaurant = await RestaurantService.getRestaurantById(restaurantId);
              if (restaurant != null) {
                return QRScanResult(
                  type: QRScanType.restaurant,
                  content: cleanContent,
                  restaurantId: restaurantId,
                  restaurant: restaurant,
                  action: QRScanAction.navigateToRestaurant,
                );
              }
            } catch (e) {
              // Restaurant service failed, treat as regular URL
            }
          }
          
          // It's a URL but not a known restaurant
          return QRScanResult(
            type: QRScanType.url,
            content: cleanContent,
            action: QRScanAction.openInBrowser,
          );
        } catch (e) {
          // URL processing failed
          return QRScanResult(
            type: QRScanType.url,
            content: cleanContent,
            action: QRScanAction.openInBrowser,
          );
        }
      }
      
      // Check if it's a custom deep link
      if (_isCustomDeepLink(cleanContent)) {
        try {
          final restaurantId = _extractRestaurantIdFromCustomLink(cleanContent);
          if (restaurantId != null) {
            try {
              final restaurant = await RestaurantService.getRestaurantById(restaurantId);
              if (restaurant != null) {
                return QRScanResult(
                  type: QRScanType.restaurant,
                  content: cleanContent,
                  restaurantId: restaurantId,
                  restaurant: restaurant,
                  action: QRScanAction.navigateToRestaurant,
                );
              }
            } catch (e) {
              // Restaurant service failed
            }
          }
        } catch (e) {
          // Deep link processing failed
        }
      }
      
      // Unknown QR content
      return QRScanResult(
        type: QRScanType.unknown,
        content: cleanContent,
        action: QRScanAction.showUnsupportedMessage,
      );
      
    } catch (e) {
      return QRScanResult(
        type: QRScanType.error,
        content: qrContent,
        errorMessage: 'Failed to parse QR code: $e',
        action: QRScanAction.showErrorMessage,
      );
    }
  }

  // Check if string is a valid URL
  bool _isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  // Check if it's a custom deep link
  bool _isCustomDeepLink(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.scheme == 'stackfood' && uri.host == 'restaurant';
    } catch (e) {
      return false;
    }
  }

  // Extract restaurant ID from URL
  String? _extractRestaurantId(String url) {
    try {
      final uri = Uri.parse(url);
      
      // Check domain patterns
      for (final entry in _restaurantDomains.entries) {
        if (uri.host.contains(entry.key)) {
          return entry.value;
        }
      }
      
      // Check path patterns
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        // Look for restaurant ID in path
        for (final segment in pathSegments) {
          if (segment.startsWith('restaurant-') || segment.startsWith('r-')) {
            final id = segment.split('-').last;
            if (RegExp(r'^\d+$').hasMatch(id)) {
              return id;
            }
          }
        }
      }
      
      // Check query parameters
      final restaurantId = uri.queryParameters['restaurant_id'] ?? 
                          uri.queryParameters['restaurantId'] ?? 
                          uri.queryParameters['id'];
      if (restaurantId != null && RegExp(r'^\d+$').hasMatch(restaurantId)) {
        return restaurantId;
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  // Extract restaurant ID from custom deep link
  String? _extractRestaurantIdFromCustomLink(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.queryParameters['id'] ?? uri.queryParameters['restaurant_id'];
    } catch (e) {
      return null;
    }
  }

  // Generate custom deep link for restaurant
  String generateRestaurantDeepLink(String restaurantId) {
    return 'stackfood://restaurant?id=$restaurantId';
  }

  // Dispose resources
  void dispose() {
    _sub?.cancel();
  }
}

// QR Scan Result models
enum QRScanType {
  restaurant,
  url,
  unknown,
  error,
}

enum QRScanAction {
  navigateToRestaurant,
  openInBrowser,
  showUnsupportedMessage,
  showErrorMessage,
}

class QRScanResult {
  final QRScanType type;
  final String content;
  final String? restaurantId;
  final Restaurant? restaurant;
  final QRScanAction action;
  final String? errorMessage;

  QRScanResult({
    required this.type,
    required this.content,
    required this.action,
    this.restaurantId,
    this.restaurant,
    this.errorMessage,
  });

  @override
  String toString() {
    return 'QRScanResult(type: $type, action: $action, restaurantId: $restaurantId)';
  }
}
