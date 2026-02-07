enum ReviewStatus {
  pending,
  approved,
  rejected,
  flagged,
}

enum ModerationStatus {
  pending,
  approved,
  rejected,
  flagged,
}

class Review {
  final String id;
  final String userId;
  final String restaurantId;
  final String? orderId;
  final int rating;
  final String comment;
  final List<String> images;
  
  // 🆕 UNIQUENESS CONSTRAINTS
  final bool isVerified;
  final bool hasOrdered;
  final DateTime reviewDate;
  final DateTime lastUpdated;
  
  // 📊 ENGAGEMENT METRICS
  final int helpfulCount;
  final int reportCount;
  final bool isHidden;
  final ModerationStatus moderationStatus;
  
  // 🔄 VERSION CONTROL
  final List<ReviewEdit> editHistory;

  Review({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.rating,
    required this.comment,
    required this.reviewDate,
    this.orderId,
    this.images = const [],
    this.isVerified = false,
    this.hasOrdered = false,
    this.lastUpdated,
    this.helpfulCount = 0,
    this.reportCount = 0,
    this.isHidden = false,
    this.moderationStatus = ModerationStatus.pending,
    this.editHistory = const [],
  });

  factory Review.fromFirebase(Map<String, dynamic> data) {
    return Review(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      restaurantId: data['restaurantId'] ?? '',
      orderId: data['orderId'],
      rating: data['rating'] ?? 0,
      comment: data['comment'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      isVerified: data['isVerified'] ?? false,
      hasOrdered: data['hasOrdered'] ?? false,
      reviewDate: DateTime.parse(data['reviewDate'] ?? DateTime.now().toIso8601String()),
      lastUpdated: data['lastUpdated'] != null
          ? DateTime.parse(data['lastUpdated'])
          : null,
      helpfulCount: data['helpfulCount'] ?? 0,
      reportCount: data['reportCount'] ?? 0,
      isHidden: data['isHidden'] ?? false,
      moderationStatus: ModerationStatus.values.firstWhere(
        (status) => status.toString() == 'ModerationStatus.${data['moderationStatus'] ?? 'pending'}',
        orElse: () => ModerationStatus.pending,
      ),
      editHistory: (data['editHistory'] as List<dynamic>?)
          ?.map((edit) => ReviewEdit.fromFirebase(edit))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'id': id,
      'userId': userId,
      'restaurantId': restaurantId,
      'orderId': orderId,
      'rating': rating,
      'comment': comment,
      'images': images,
      'isVerified': isVerified,
      'hasOrdered': hasOrdered,
      'reviewDate': reviewDate.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
      'helpfulCount': helpfulCount,
      'reportCount': reportCount,
      'isHidden': isHidden,
      'moderationStatus': moderationStatus.toString().split('.').last,
      'editHistory': editHistory.map((edit) => edit.toFirebase()).toList(),
    };
  }

  Review copyWith({
    String? comment,
    int? rating,
    List<String>? images,
    ModerationStatus? moderationStatus,
    DateTime? lastUpdated,
    String? editReason,
  }) {
    return Review(
      id: id,
      userId: userId,
      restaurantId: restaurantId,
      orderId: orderId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      images: images ?? this.images,
      isVerified: isVerified,
      hasOrdered: hasOrdered,
      reviewDate: reviewDate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      helpfulCount: helpfulCount,
      reportCount: reportCount,
      isHidden: isHidden,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      editHistory: editReason != null
          ? [...editHistory, ReviewEdit(
              previousRating: rating,
              previousComment: this.comment,
              editedAt: DateTime.now(),
              editReason: editReason,
            )]
          : editHistory,
    );
  }
}

class ReviewEdit {
  final int previousRating;
  final String previousComment;
  final DateTime editedAt;
  final String editReason;

  ReviewEdit({
    required this.previousRating,
    required this.previousComment,
    required this.editedAt,
    required this.editReason,
  });

  factory ReviewEdit.fromFirebase(Map<String, dynamic> data) {
    return ReviewEdit(
      previousRating: data['previousRating'] ?? 0,
      previousComment: data['previousComment'] ?? '',
      editedAt: DateTime.parse(data['editedAt'] ?? DateTime.now().toIso8601String()),
      editReason: data['editReason'] ?? '',
    );
  }

  Map<String, dynamic> toFirebase() {
    return {
      'previousRating': previousRating,
      'previousComment': previousComment,
      'editedAt': editedAt.toIso8601String(),
      'editReason': editReason,
    };
  }
}

class UserRestaurantReview {
  final String userId;
  final String restaurantId;
  final String reviewId;
  final bool hasReviewed;
  final DateTime firstReviewDate;
  final DateTime lastReviewDate;
  final int reviewCount;
  final bool canReview;
  final bool hasOrderedFromRestaurant;
  final int orderCount;
  final double totalSpent;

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
    };
  }
}
