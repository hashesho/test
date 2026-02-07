import 'cart_item.dart';
import 'restaurant.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  readyForPickup,
  onTheWay,
  delivered,
  cancelled,
}

class OrderStatusUpdate {
  final String status;
  final DateTime timestamp;
  final String? updatedBy;
  final String? reason;

  OrderStatusUpdate({
    required this.status,
    required this.timestamp,
    this.updatedBy,
    this.reason,
  });

  factory OrderStatusUpdate.fromFirebase(Map<String, dynamic> data) {
    return OrderStatusUpdate(
      status: data['status'] ?? '',
      timestamp: DateTime.parse(data['timestamp'] ?? DateTime.now().toIso8601String()),
      updatedBy: data['updatedBy'],
      reason: data['reason'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'updatedBy': updatedBy,
      'reason': reason,
    };
  }
}

class DeliveryInfo {
  final String? deliveryAddress;
  final String? deliveryInstructions;
  final DateTime? pickupTime;
  final DateTime? deliveryTime;
  final double? deliveryDistance;
  final String? deliveryZone;
  final bool? isRushDelivery;

  DeliveryInfo({
    this.deliveryAddress,
    this.deliveryInstructions,
    this.pickupTime,
    this.deliveryTime,
    this.deliveryDistance,
    this.deliveryZone,
    this.isRushDelivery,
  });

  factory DeliveryInfo.fromFirebase(Map<String, dynamic> data) {
    return DeliveryInfo(
      deliveryAddress: data['deliveryAddress'],
      deliveryInstructions: data['deliveryInstructions'],
      pickupTime: data['pickupTime'] != null
          ? DateTime.parse(data['pickupTime'])
          : null,
      deliveryTime: data['deliveryTime'] != null
          ? DateTime.parse(data['deliveryTime'])
          : null,
      deliveryDistance: data['deliveryDistance']?.toDouble(),
      deliveryZone: data['deliveryZone'],
      isRushDelivery: data['isRushDelivery'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'deliveryAddress': deliveryAddress,
      'deliveryInstructions': deliveryInstructions,
      'pickupTime': pickupTime?.toIso8601String(),
      'deliveryTime': deliveryTime?.toIso8601String(),
      'deliveryDistance': deliveryDistance,
      'deliveryZone': deliveryZone,
      'isRushDelivery': isRushDelivery,
    };
  }
}

class PaymentInfo {
  final String paymentMethod;
  final String? paymentStatus;
  final String? transactionId;
  final DateTime? paymentDate;
  final double? amount;
  final String? currency;
  final Map<String, dynamic>? paymentDetails;

  PaymentInfo({
    required this.paymentMethod,
    this.paymentStatus,
    this.transactionId,
    this.paymentDate,
    this.amount,
    this.currency,
    this.paymentDetails,
  });

  factory PaymentInfo.fromFirebase(Map<String, dynamic> data) {
    return PaymentInfo(
      paymentMethod: data['paymentMethod'] ?? '',
      paymentStatus: data['paymentStatus'],
      transactionId: data['transactionId'],
      paymentDate: data['paymentDate'] != null
          ? DateTime.parse(data['paymentDate'])
          : null,
      amount: data['amount']?.toDouble(),
      currency: data['currency'],
      paymentDetails: data['paymentDetails'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'transactionId': transactionId,
      'paymentDate': paymentDate?.toIso8601String(),
      'amount': amount,
      'currency': currency,
      'paymentDetails': paymentDetails,
    };
  }
}

class CustomerNotes {
  final String? specialInstructions;
  final String? deliveryNotes;
  final String? contactNumber;
  final bool? isGiftOrder;
  final String? giftMessage;

  CustomerNotes({
    this.specialInstructions,
    this.deliveryNotes,
    this.contactNumber,
    this.isGiftOrder,
    this.giftMessage,
  });

  factory CustomerNotes.fromFirebase(Map<String, dynamic> data) {
    return CustomerNotes(
      specialInstructions: data['specialInstructions'],
      deliveryNotes: data['deliveryNotes'],
      contactNumber: data['contactNumber'],
      isGiftOrder: data['isGiftOrder'],
      giftMessage: data['giftMessage'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'specialInstructions': specialInstructions,
      'deliveryNotes': deliveryNotes,
      'contactNumber': contactNumber,
      'isGiftOrder': isGiftOrder,
      'giftMessage': giftMessage,
    };
  }
}

class RestaurantInfo {
  final String restaurantId;
  final String restaurantName;
  final String restaurantAddress;
  final String? restaurantPhone;
  final String? restaurantEmail;
  final double? preparationTime;
  final bool? isAcceptingOrders;

  RestaurantInfo({
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantAddress,
    this.restaurantPhone,
    this.restaurantEmail,
    this.preparationTime,
    this.isAcceptingOrders,
  });

  factory RestaurantInfo.fromFirebase(Map<String, dynamic> data) {
    return RestaurantInfo(
      restaurantId: data['restaurantId'] ?? '',
      restaurantName: data['restaurantName'] ?? '',
      restaurantAddress: data['restaurantAddress'] ?? '',
      restaurantPhone: data['restaurantPhone'],
      restaurantEmail: data['restaurantEmail'],
      preparationTime: data['preparationTime']?.toDouble(),
      isAcceptingOrders: data['isAcceptingOrders'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'restaurantAddress': restaurantAddress,
      'restaurantPhone': restaurantPhone,
      'restaurantEmail': restaurantEmail,
      'preparationTime': preparationTime,
      'isAcceptingOrders': isAcceptingOrders,
    };
  }
}

class AnalyticsData {
  final String? source; // 'app', 'web', 'qr_code'
  final String? deviceType;
  final String? platform;
  final Map<String, dynamic>? sessionData;
  final DateTime? orderPlacedAt;
  final int? estimatedPrepTime;
  final int? actualPrepTime;

  AnalyticsData({
    this.source,
    this.deviceType,
    this.platform,
    this.sessionData,
    this.orderPlacedAt,
    this.estimatedPrepTime,
    this.actualPrepTime,
  });

  factory AnalyticsData.fromFirebase(Map<String, dynamic> data) {
    return AnalyticsData(
      source: data['source'],
      deviceType: data['deviceType'],
      platform: data['platform'],
      sessionData: data['sessionData'],
      orderPlacedAt: data['orderPlacedAt'] != null
          ? DateTime.parse(data['orderPlacedAt'])
          : null,
      estimatedPrepTime: data['estimatedPrepTime'],
      actualPrepTime: data['actualPrepTime'],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'source': source,
      'deviceType': deviceType,
      'platform': platform,
      'sessionData': sessionData,
      'orderPlacedAt': orderPlacedAt?.toIso8601String(),
      'estimatedPrepTime': estimatedPrepTime,
      'actualPrepTime': actualPrepTime,
    };
  }
}

class Order {
  final String id;
  final String userId;
  final Restaurant restaurant;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime? estimatedDeliveryTime;
  final DateTime? deliveredAt;
  final String? trackingId;
  final String? deliveryPersonName;
  final String? deliveryPersonPhone;
  final String paymentMethod;
  final String specialInstructions;
  
  // 🆕 ENHANCED FIELDS
  final double serviceFee;
  final double tax;
  final double tip;
  final String? promoCode;
  final double discountAmount;
  final String? orderType; // 'delivery', 'pickup', 'dine_in'
  final Map<String, dynamic> orderMetadata;
  final List<OrderStatusUpdate> statusHistory;
  final DeliveryInfo? deliveryInfo;
  final PaymentInfo? paymentInfo;
  final CustomerNotes? customerNotes;
  final RestaurantInfo? restaurantInfo;
  final AnalyticsData? analytics;

  Order({
    required this.id,
    required this.userId,
    required this.restaurant,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.deliveryAddress,
    required this.status,
    required this.orderDate,
    required this.paymentMethod,
    required this.specialInstructions,
    this.estimatedDeliveryTime,
    this.deliveredAt,
    this.trackingId,
    this.deliveryPersonName,
    this.deliveryPersonPhone,
    
    // 🆕 ENHANCED FIELDS
    this.serviceFee = 0.0,
    this.tax = 0.0,
    this.tip = 0.0,
    this.promoCode,
    this.discountAmount = 0.0,
    this.orderType,
    this.orderMetadata = const {},
    this.statusHistory = const [],
    this.deliveryInfo,
    this.paymentInfo,
    this.customerNotes,
    this.restaurantInfo,
    this.analytics,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      restaurant: Restaurant.fromJson(json['restaurant']),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => CartItem.fromJson(item))
          .toList() ?? [],
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 0.0).toDouble(),
      total: (json['total'] ?? 0.0).toDouble(),
      deliveryAddress: json['deliveryAddress'] ?? '',
      status: OrderStatus.values.firstWhere(
        (e) => e.toString() == 'OrderStatus.${json['status']}',
        orElse: () => OrderStatus.pending,
      ),
      orderDate: DateTime.parse(json['orderDate'] ?? DateTime.now().toIso8601String()),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.parse(json['estimatedDeliveryTime'])
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'])
          : null,
      trackingId: json['trackingId'],
      deliveryPersonName: json['deliveryPersonName'],
      deliveryPersonPhone: json['deliveryPersonPhone'],
      paymentMethod: json['paymentMethod'] ?? 'cash',
      specialInstructions: json['specialInstructions'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'restaurant': restaurant.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'deliveryAddress': deliveryAddress,
      'status': status.toString().split('.').last,
      'orderDate': orderDate.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'trackingId': trackingId,
      'deliveryPersonName': deliveryPersonName,
      'deliveryPersonPhone': deliveryPersonPhone,
      'paymentMethod': paymentMethod,
      'specialInstructions': specialInstructions,
    };
  }

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.readyForPickup:
        return 'Ready for Pickup';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isCompleted => status == OrderStatus.delivered;
  bool get isActive => !isCompleted && status != OrderStatus.cancelled;
}
