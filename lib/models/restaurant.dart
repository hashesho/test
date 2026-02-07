class QRCodeUsage {
  final int scanCount;
  final DateTime? lastScanned;
  final int uniqueScanners;
  final double conversionRate;

  const QRCodeUsage({
    this.scanCount = 0,
    this.lastScanned,
    this.uniqueScanners = 0,
    this.conversionRate = 0.0,
  });

  factory QRCodeUsage.fromJson(Map<String, dynamic> json) {
    return QRCodeUsage(
      scanCount: json['scanCount'] ?? 0,
      lastScanned: json['lastScanned'] != null
          ? DateTime.parse(json['lastScanned'])
          : null,
      uniqueScanners: json['uniqueScanners'] ?? 0,
      conversionRate: (json['conversionRate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scanCount': scanCount,
      'lastScanned': lastScanned?.toIso8601String(),
      'uniqueScanners': uniqueScanners,
      'conversionRate': conversionRate,
    };
  }
}

class MenuAccessStats {
  final int directAccessCount;
  final int qrAccessCount;
  final int appAccessCount;
  final int totalViews;
  final double averageViewDuration;

  const MenuAccessStats({
    this.directAccessCount = 0,
    this.qrAccessCount = 0,
    this.appAccessCount = 0,
    this.totalViews = 0,
    this.averageViewDuration = 0.0,
  });

  factory MenuAccessStats.fromJson(Map<String, dynamic> json) {
    return MenuAccessStats(
      directAccessCount: json['directAccessCount'] ?? 0,
      qrAccessCount: json['qrAccessCount'] ?? 0,
      appAccessCount: json['appAccessCount'] ?? 0,
      totalViews: json['totalViews'] ?? 0,
      averageViewDuration: (json['averageViewDuration'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'directAccessCount': directAccessCount,
      'qrAccessCount': qrAccessCount,
      'appAccessCount': appAccessCount,
      'totalViews': totalViews,
      'averageViewDuration': averageViewDuration,
    };
  }
}

class ReviewStats {
  final int totalReviews;
  final double averageRating;
  final Map<String, int> ratingDistribution;
  final int verifiedReviews;
  final int recentReviews;
  final DateTime? lastReviewDate;

  const ReviewStats({
    this.totalReviews = 0,
    this.averageRating = 0.0,
    this.ratingDistribution = const {},
    this.verifiedReviews = 0,
    this.recentReviews = 0,
    this.lastReviewDate,
  });

  factory ReviewStats.fromJson(Map<String, dynamic> json) {
    return ReviewStats(
      totalReviews: json['totalReviews'] ?? 0,
      averageRating: (json['averageRating'] ?? 0.0).toDouble(),
      ratingDistribution: Map<String, int>.from(json['ratingDistribution'] ?? {}),
      verifiedReviews: json['verifiedReviews'] ?? 0,
      recentReviews: json['recentReviews'] ?? 0,
      lastReviewDate: json['lastReviewDate'] != null
          ? DateTime.parse(json['lastReviewDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalReviews': totalReviews,
      'averageRating': averageRating,
      'ratingDistribution': ratingDistribution,
      'verifiedReviews': verifiedReviews,
      'recentReviews': recentReviews,
      'lastReviewDate': lastReviewDate?.toIso8601String(),
    };
  }
}

class UserEngagement {
  final int uniqueReviewers;
  final int repeatCustomers;
  final double customerLoyalty;
  final double reviewFrequency;

  const UserEngagement({
    this.uniqueReviewers = 0,
    this.repeatCustomers = 0,
    this.customerLoyalty = 0.0,
    this.reviewFrequency = 0.0,
  });

  factory UserEngagement.fromJson(Map<String, dynamic> json) {
    return UserEngagement(
      uniqueReviewers: json['uniqueReviewers'] ?? 0,
      repeatCustomers: json['repeatCustomers'] ?? 0,
      customerLoyalty: (json['customerLoyalty'] ?? 0.0).toDouble(),
      reviewFrequency: (json['reviewFrequency'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uniqueReviewers': uniqueReviewers,
      'repeatCustomers': repeatCustomers,
      'customerLoyalty': customerLoyalty,
      'reviewFrequency': reviewFrequency,
    };
  }
}

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String coverImage;
  final double rating;
  final int deliveryTime;
  final double deliveryFee;
  final String cuisine;
  final String address;
  final bool isOpen;
  final List<String> categories;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? phone;
  final double? latitude;
  final double? longitude;
  
  // 🆕 OWNER MANAGEMENT
  final String? ownerId;
  final List<String> ownerIds;
  final String? status;
  final DateTime? approvedAt;
  final String? approvedBy;
  final String? rejectionReason;
  
  // 📊 BUSINESS INFO
  final String? businessLicense;
  final String? taxId;
  final String? businessPhone;
  final String? businessEmail;
  final String? website;
  
  // 🍳 OPERATIONAL
  final int preparationTime;
  final double minimumOrder;
  final int deliveryRadius;
  final Map<String, Map<String, String>> operatingHours;
  
  // 📱 QR CODE MENU ACCESS
  final String? qrCodeUrl;
  final bool qrCodeGenerated;
  final DateTime? qrCodeGeneratedAt;
  final String? qrCodeGeneratedBy;
  final DateTime? qrCodeExpiry;
  final QRCodeUsage qrCodeUsage;
  final MenuAccessStats menuAccessStats;
  
  // 🍽 MENU INFORMATION
  final String? menuUrl;
  final bool hasDigitalMenu;
  final String? menuType;
  final DateTime? menuLastUpdated;
  
  // 📊 ANALYTICS
  final int totalOrders;
  final double totalRevenue;
  final double averageRating;
  final double popularityScore;
  final ReviewStats reviewStats;
  final UserEngagement userEngagement;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.coverImage,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.cuisine,
    required this.address,
    required this.isOpen,
    required this.categories,
    this.facebookUrl,
    this.instagramUrl,
    this.phone,
    this.latitude,
    this.longitude,
    
    // 🆕 OWNER MANAGEMENT
    this.ownerId,
    this.ownerIds = const [],
    this.status,
    this.approvedAt,
    this.approvedBy,
    this.rejectionReason,
    
    // 📊 BUSINESS INFO
    this.businessLicense,
    this.taxId,
    this.businessPhone,
    this.businessEmail,
    this.website,
    
    // 🍳 OPERATIONAL
    this.preparationTime = 15,
    this.minimumOrder = 0.0,
    this.deliveryRadius = 10,
    this.operatingHours = const {},
    
    // 📱 QR CODE MENU ACCESS
    this.qrCodeUrl,
    this.qrCodeGenerated = false,
    this.qrCodeGeneratedAt,
    this.qrCodeGeneratedBy,
    this.qrCodeExpiry,
    this.qrCodeUsage = const QRCodeUsage(),
    this.menuAccessStats = const MenuAccessStats(),
    
    // 🍽 MENU INFORMATION
    this.menuUrl,
    this.hasDigitalMenu = false,
    this.menuType,
    this.menuLastUpdated,
    
    // 📊 ANALYTICS
    this.totalOrders = 0,
    this.totalRevenue = 0.0,
    this.averageRating = 0.0,
    this.popularityScore = 0.0,
    this.reviewStats = const ReviewStats(),
    this.userEngagement = const UserEngagement(),
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      coverImage: json['coverImage'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      deliveryTime: json['deliveryTime'] ?? 30,
      deliveryFee: (json['deliveryFee'] ?? 0.0).toDouble(),
      cuisine: json['cuisine'] ?? '',
      address: json['address'] ?? '',
      isOpen: json['isOpen'] ?? true,
      categories: List<String>.from(json['categories'] ?? []),
      facebookUrl: json['facebookUrl'],
      instagramUrl: json['instagramUrl'],
      phone: json['phone'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'coverImage': coverImage,
      'rating': rating,
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'cuisine': cuisine,
      'address': address,
      'isOpen': isOpen,
      'categories': categories,
      'facebookUrl': facebookUrl,
      'instagramUrl': instagramUrl,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
