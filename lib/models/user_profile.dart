enum UserRole {
  customer,
  owner,
  admin;
  
  String get displayName {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.owner:
        return 'Restaurant Owner';
      case UserRole.admin:
        return 'Administrator';
    }
  }
}

class OrderHistory {
  final int totalOrders;
  final double totalSpent;
  final String? favoriteRestaurantId;
  final String? favoriteCuisine;
  final double averageOrderValue;
  final DateTime? lastOrderDate;
  final String orderFrequency;
  final String preferredDeliveryTime;
  final int loyaltyPoints;
  final String membershipLevel;
  final int rewardsAvailable;
  final double cancellationRate;
  final int averageDeliveryTime;
  final List<RecentOrder> recentOrders;
  final String preferredPaymentMethod;
  final List<PaymentMethod> savedPaymentMethods;

  const OrderHistory({
    this.totalOrders = 0,
    this.totalSpent = 0.0,
    this.favoriteRestaurantId,
    this.favoriteCuisine,
    this.averageOrderValue = 0.0,
    this.lastOrderDate,
    this.orderFrequency = 'occasional',
    this.preferredDeliveryTime = 'evening',
    this.loyaltyPoints = 0,
    this.membershipLevel = 'bronze',
    this.rewardsAvailable = 0,
    this.cancellationRate = 0.0,
    this.averageDeliveryTime = 30,
    this.recentOrders = const [],
    this.preferredPaymentMethod = 'cash',
    this.savedPaymentMethods = const [],
  });

  factory OrderHistory.fromFirebase(Map<String, dynamic> data) {
    return OrderHistory(
      totalOrders: data['totalOrders'] ?? 0,
      totalSpent: (data['totalSpent'] ?? 0.0).toDouble(),
      favoriteRestaurantId: data['favoriteRestaurantId'],
      favoriteCuisine: data['favoriteCuisine'],
      averageOrderValue: (data['averageOrderValue'] ?? 0.0).toDouble(),
      lastOrderDate: data['lastOrderDate'] != null 
          ? DateTime.parse(data['lastOrderDate']) 
          : null,
      orderFrequency: data['orderFrequency'] ?? 'occasional',
      preferredDeliveryTime: data['preferredDeliveryTime'] ?? 'evening',
      loyaltyPoints: data['loyaltyPoints'] ?? 0,
      membershipLevel: data['membershipLevel'] ?? 'bronze',
      rewardsAvailable: data['rewardsAvailable'] ?? 0,
      cancellationRate: (data['cancellationRate'] ?? 0.0).toDouble(),
      averageDeliveryTime: data['averageDeliveryTime'] ?? 30,
      recentOrders: (data['recentOrders'] as List<dynamic>?)
          ?.map((order) => RecentOrder.fromFirebase(order))
          .toList() ?? [],
      preferredPaymentMethod: data['preferredPaymentMethod'] ?? 'cash',
      savedPaymentMethods: (data['savedPaymentMethods'] as List<dynamic>?)
          ?.map((method) => PaymentMethod.fromFirebase(method))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'totalOrders': totalOrders,
      'totalSpent': totalSpent,
      'favoriteRestaurantId': favoriteRestaurantId,
      'favoriteCuisine': favoriteCuisine,
      'averageOrderValue': averageOrderValue,
      'lastOrderDate': lastOrderDate?.toIso8601String(),
      'orderFrequency': orderFrequency,
      'preferredDeliveryTime': preferredDeliveryTime,
      'loyaltyPoints': loyaltyPoints,
      'membershipLevel': membershipLevel,
      'rewardsAvailable': rewardsAvailable,
      'cancellationRate': cancellationRate,
      'averageDeliveryTime': averageDeliveryTime,
      'recentOrders': recentOrders.map((order) => order.toFirebase()).toList(),
      'preferredPaymentMethod': preferredPaymentMethod,
      'savedPaymentMethods': savedPaymentMethods.map((method) => method.toFirebase()).toList(),
    };
  }
}

class RecentOrder {
  final String orderId;
  final String restaurantName;
  final String restaurantId;
  final DateTime orderDate;
  final double total;
  final String status;
  final int itemsCount;
  final int? rating;
  final bool hasReviewed;

  const RecentOrder({
    required this.orderId,
    required this.restaurantName,
    required this.restaurantId,
    required this.orderDate,
    required this.total,
    required this.status,
    required this.itemsCount,
    this.rating,
    this.hasReviewed = false,
  });

  factory RecentOrder.fromFirebase(Map<String, dynamic> data) {
    return RecentOrder(
      orderId: data['orderId'] ?? '',
      restaurantName: data['restaurantName'] ?? '',
      restaurantId: data['restaurantId'] ?? '',
      orderDate: DateTime.parse(data['orderDate'] ?? DateTime.now().toIso8601String()),
      total: (data['total'] ?? 0.0).toDouble(),
      status: data['status'] ?? 'pending',
      itemsCount: data['itemsCount'] ?? 0,
      rating: data['rating'],
      hasReviewed: data['hasReviewed'] ?? false,
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'orderId': orderId,
      'restaurantName': restaurantName,
      'restaurantId': restaurantId,
      'orderDate': orderDate.toIso8601String(),
      'total': total,
      'status': status,
      'itemsCount': itemsCount,
      'rating': rating,
      'hasReviewed': hasReviewed,
    };
  }
}

class PaymentMethod {
  final String id;
  final String type;
  final String last4;
  final String brand;
  final DateTime expiryDate;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.last4,
    required this.brand,
    required this.expiryDate,
    this.isDefault = false,
  });

  factory PaymentMethod.fromFirebase(Map<String, dynamic> data) {
    return PaymentMethod(
      id: data['id'] ?? '',
      type: data['type'] ?? 'card',
      last4: data['last4'] ?? '',
      brand: data['brand'] ?? '',
      expiryDate: DateTime.parse(data['expiryDate'] ?? DateTime.now().toIso8601String()),
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'id': id,
      'type': type,
      'last4': last4,
      'brand': brand,
      'expiryDate': expiryDate.toIso8601String(),
      'isDefault': isDefault,
    };
  }
}

class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic> preferences;
  final bool isProfileComplete;
  
  // 🆕 ROLE SYSTEM
  final UserRole role;
  final Map<String, bool> permissions;
  
  // 🍳 RESTAURANT OWNER FIELDS
  final String? ownedRestaurantId;
  final String? restaurantStatus;
  final String? businessLicense;
  final String? taxId;
  final String? businessAddress;
  final String? businessPhone;
  
  // 👑 ADMIN FIELDS
  final String? adminLevel;
  final String? department;
  final List<String>? adminPermissions;
  
  // 📊 ORDER HISTORY
  final OrderHistory orderHistory;
  
  // 🔒 VERIFICATION
  final bool isVerified;
  final bool isActive;

  UserProfile({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.photoUrl,
    this.createdAt,
    this.lastLoginAt,
    this.preferences = const {},
    this.isProfileComplete = false,
    this.permissions = const {},
    this.ownedRestaurantId,
    this.restaurantStatus,
    this.businessLicense,
    this.taxId,
    this.businessAddress,
    this.businessPhone,
    this.adminLevel,
    this.department,
    this.adminPermissions,
    this.orderHistory = const OrderHistory(),
    this.isVerified = false,
    this.isActive = true,
  });

  // Create from Firebase data
  factory UserProfile.fromFirebase(Map<String, dynamic> data, String uid) {
    return UserProfile(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      firstName: data['firstName'],
      lastName: data['lastName'],
      phoneNumber: data['phoneNumber'],
      photoUrl: data['photoUrl'],
      createdAt: data['createdAt'] != null 
          ? DateTime.parse(data['createdAt']) 
          : null,
      lastLoginAt: data['lastLoginAt'] != null 
          ? DateTime.parse(data['lastLoginAt']) 
          : null,
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
      isProfileComplete: data['isProfileComplete'] ?? false,
      
      // 🆕 ROLE SYSTEM
      role: UserRole.values.firstWhere(
        (role) => role.toString() == 'UserRole.${data['role'] ?? 'customer'}',
        orElse: () => UserRole.customer,
      ),
      permissions: Map<String, bool>.from(data['permissions'] ?? {}),
      
      // 🍳 RESTAURANT OWNER FIELDS
      ownedRestaurantId: data['ownedRestaurantId'],
      restaurantStatus: data['restaurantStatus'],
      businessLicense: data['businessLicense'],
      taxId: data['taxId'],
      businessAddress: data['businessAddress'],
      businessPhone: data['businessPhone'],
      
      // 👑 ADMIN FIELDS
      adminLevel: data['adminLevel'],
      department: data['department'],
      adminPermissions: data['adminPermissions'] != null 
          ? List<String>.from(data['adminPermissions'])
          : null,
      
      // 📊 ORDER HISTORY
      orderHistory: data['orderHistory'] != null
          ? OrderHistory.fromFirebase(data['orderHistory']) // TODO: Fix OrderHistory.fromFirebase method
          : const OrderHistory(),
      
      // 🔒 VERIFICATION
      isVerified: data['isVerified'] ?? false,
      isActive: data['isActive'] ?? true,
    );
  }

  // Convert to Firebase format
  Map<String, dynamic> toFirebase() {
    return {
      'email': email,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'createdAt': createdAt?.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'preferences': preferences,
      'isProfileComplete': isProfileComplete,
      
      // 🆕 ROLE SYSTEM
      'role': role.toString().split('.').last,
      'permissions': permissions,
      
      // 🍳 RESTAURANT OWNER FIELDS
      'ownedRestaurantId': ownedRestaurantId,
      'restaurantStatus': restaurantStatus,
      'businessLicense': businessLicense,
      'taxId': taxId,
      'businessAddress': businessAddress,
      'businessPhone': businessPhone,
      
      // 👑 ADMIN FIELDS
      'adminLevel': adminLevel,
      'department': department,
      'adminPermissions': adminPermissions,
      
      // 📊 ORDER HISTORY
      'orderHistory': orderHistory.toFirebase(),
      
      // 🔒 VERIFICATION
      'isVerified': isVerified,
      'isActive': isActive,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  // Create copy with updated fields
  UserProfile copyWith({
    String? displayName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? photoUrl,
    Map<String, dynamic>? preferences,
    bool? isProfileComplete,
    DateTime? lastLoginAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      role: role,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      preferences: preferences ?? this.preferences,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      permissions: permissions,
      ownedRestaurantId: ownedRestaurantId,
      restaurantStatus: restaurantStatus,
      businessLicense: businessLicense,
      taxId: taxId,
      businessAddress: businessAddress,
      businessPhone: businessPhone,
      adminLevel: adminLevel,
      department: department,
      adminPermissions: adminPermissions,
      orderHistory: orderHistory,
      isVerified: isVerified,
      isActive: isActive,
    );
  }

  // Get full name
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return displayName ?? email.split('@')[0];
  }

  // Check if profile has basic info
  bool get hasBasicInfo {
    return (displayName != null && displayName!.isNotEmpty) ||
           (firstName != null && firstName!.isNotEmpty);
  }

  // Check if profile has contact info
  bool get hasContactInfo {
    return phoneNumber != null && phoneNumber!.isNotEmpty;
  }

  // Profile completion percentage
  double get completionPercentage {
    int completedFields = 0;
    int totalFields = 5; // displayName, firstName, lastName, phoneNumber, photoUrl

    if (displayName != null && displayName!.isNotEmpty) completedFields++;
    if (firstName != null && firstName!.isNotEmpty) completedFields++;
    if (lastName != null && lastName!.isNotEmpty) completedFields++;
    if (phoneNumber != null && phoneNumber!.isNotEmpty) completedFields++;
    if (photoUrl != null && photoUrl!.isNotEmpty) completedFields++;

    return completedFields / totalFields;
  }
}
