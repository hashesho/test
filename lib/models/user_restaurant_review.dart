class UserRestaurantReview {
  final String userId;
  final String restaurantId;
  final String reviewId;
  final bool hasReviewed;
  final DateTime firstReviewDate;
  final DateTime? lastReviewDate;
  final int reviewCount;
  final bool canReview;
  final bool hasOrderedFromRestaurant;
  final int orderCount;
  final double totalSpent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserRestaurantReview({
    required this.userId,
    required this.restaurantId,
    required this.reviewId,
    required this.hasReviewed,
    required this.firstReviewDate,
    this.lastReviewDate,
    this.reviewCount = 1,
    this.canReview = false,
    this.hasOrderedFromRestaurant = false,
    this.orderCount = 0,
    this.totalSpent = 0.0,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserRestaurantReview.fromFirebase(Map<String, dynamic> data) {
    return UserRestaurantReview(
      userId: data['userId'] ?? '',
      restaurantId: data['restaurantId'] ?? '',
      reviewId: data['reviewId'] ?? '',
      hasReviewed: data['hasReviewed'] ?? false,
      firstReviewDate: DateTime.parse(data['firstReviewDate'] ?? DateTime.now().toIso8601String()),
      lastReviewDate: data['lastReviewDate'] != null
          ? DateTime.parse(data['lastReviewDate'])
          : null,
      reviewCount: data['reviewCount'] ?? 1,
      canReview: data['canReview'] ?? false,
      hasOrderedFromRestaurant: data['hasOrderedFromRestaurant'] ?? false,
      orderCount: data['orderCount'] ?? 0,
      totalSpent: (data['totalSpent'] ?? 0.0).toDouble(),
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'userId': userId,
      'restaurantId': restaurantId,
      'reviewId': reviewId,
      'hasReviewed': hasReviewed,
      'firstReviewDate': firstReviewDate.toIso8601String(),
      'lastReviewDate': lastReviewDate?.toIso8601String(),
      'reviewCount': reviewCount,
      'canReview': canReview,
      'hasOrderedFromRestaurant': hasOrderedFromRestaurant,
      'orderCount': orderCount,
      'totalSpent': totalSpent,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
