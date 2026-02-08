import 'dart:math';
import 'package:flutter/foundation.dart';
import '../services/firebase_service.dart';
import '../utils/app_exceptions.dart';
import '../models/user_profile.dart';

/// Loyalty program service for points, levels, and rewards
class LoyaltyService {
  static final LoyaltyService _instance = LoyaltyService._internal();
  factory LoyaltyService() => _instance;
  LoyaltyService._internal();

  // Points configuration
  static const int _pointsPerDollarSpent = 1;
  static const int _pointsForReferral = 100;
  static const int _pointsForReview = 10;
  static const int _pointsForSignup = 50;

  // Level thresholds
  static const Map<MembershipLevel, int> _levelThresholds = {
    MembershipLevel.bronze: 0,
    MembershipLevel.silver: 500,
    MembershipLevel.gold: 1500,
    MembershipLevel.platinum: 3000,
  };

  // Benefits by level
  static const Map<MembershipLevel, Map<String, dynamic>> _levelBenefits = {
    MembershipLevel.bronze: {
      'deliveryFeeDiscount': 0.0,
      'pointsMultiplier': 1.0,
      'freeDeliveryThreshold': 25.0,
      'birthdayBonus': 50,
    },
    MembershipLevel.silver: {
      'deliveryFeeDiscount': 0.25, // 25% off delivery
      'pointsMultiplier': 1.25, // 25% more points
      'freeDeliveryThreshold': 20.0,
      'birthdayBonus': 100,
    },
    MembershipLevel.gold: {
      'deliveryFeeDiscount': 0.5, // 50% off delivery
      'pointsMultiplier': 1.5, // 50% more points
      'freeDeliveryThreshold': 15.0,
      'birthdayBonus': 200,
    },
    MembershipLevel.platinum: {
      'deliveryFeeDiscount': 1.0, // Free delivery
      'pointsMultiplier': 2.0, // Double points
      'freeDeliveryThreshold': 0.0, // Always free
      'birthdayBonus': 500,
    },
  };

  /// Add points to user account
  Future<void> addPoints(String userId, int points, String reason) async {
    try {
      final currentProfile = await _getUserProfile(userId);
      final newPoints = (currentProfile.loyaltyPoints ?? 0) + points;

      // Check for level up
      final newLevel = _calculateLevel(newPoints);
      final levelUp = newLevel != currentProfile.membershipLevel;

      // Update profile
      await _updateUserPoints(userId, newPoints, newLevel);

      // Add points transaction
      await _addPointsTransaction(userId, points, reason, newPoints);

      // Handle level up
      if (levelUp) {
        await _handleLevelUp(userId, currentProfile.membershipLevel ?? MembershipLevel.bronze, newLevel);
      }

      if (kDebugMode) {
        print('✅ Added $points points to user $userId for: $reason');
        if (levelUp) {
          print('🎉 User $userId leveled up to ${newLevel.name}!');
        }
      }
    } catch (e) {
      throw AppException.firestore('Failed to add loyalty points', originalError: e);
    }
  }

  /// Award points for order completion
  Future<void> awardOrderPoints(String userId, double orderTotal) async {
    try {
      final currentProfile = await _getUserProfile(userId);
      final level = currentProfile.membershipLevel ?? MembershipLevel.bronze;
      final multiplier = _levelBenefits[level]!['pointsMultiplier'] as double;

      final basePoints = (orderTotal * _pointsPerDollarSpent).round();
      final bonusPoints = (basePoints * (multiplier - 1.0)).round();
      final totalPoints = basePoints + bonusPoints;

      await addPoints(userId, totalPoints, 'Order completion: \$${orderTotal.toStringAsFixed(2)}');

      if (bonusPoints > 0) {
        if (kDebugMode) {
          print('🎁 Bonus points: $bonusPoints (${((multiplier - 1) * 100).round()}% level bonus)');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to award order points: $e');
      }
    }
  }

  /// Award referral points
  Future<void> awardReferralPoints(String referrerId, String newUserId) async {
    try {
      await addPoints(referrerId, _pointsForReferral, 'Referral bonus for new user');
      await addPoints(newUserId, _pointsForSignup, 'Welcome bonus for joining');

      if (kDebugMode) {
        print('👥 Referral chain: $referrerId -> $newUserId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to award referral points: $e');
      }
    }
  }

  /// Award review points
  Future<void> awardReviewPoints(String userId) async {
    try {
      await addPoints(userId, _pointsForReview, 'Review submission bonus');
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to award review points: $e');
      }
    }
  }

  /// Redeem points for rewards
  Future<bool> redeemPoints(String userId, int pointsCost, String rewardDescription) async {
    try {
      final currentProfile = await _getUserProfile(userId);
      final currentPoints = currentProfile.loyaltyPoints ?? 0;

      if (currentPoints < pointsCost) {
        throw AppException.validation('Insufficient points for redemption');
      }

      final newPoints = currentPoints - pointsCost;
      final newLevel = _calculateLevel(newPoints);

      // Update points
      await _updateUserPoints(userId, newPoints, newLevel);

      // Add redemption transaction
      await _addPointsTransaction(userId, -pointsCost, 'Redeemed: $rewardDescription', newPoints);

      if (kDebugMode) {
        print('🎁 User $userId redeemed $pointsCost points for: $rewardDescription');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to redeem points: $e');
      }
      return false;
    }
  }

  /// Get available rewards
  List<Reward> getAvailableRewards() {
    return [
      Reward(
        id: 'free_delivery',
        title: 'Free Delivery',
        description: 'Waived delivery fee on your next order',
        pointsCost: 200,
        icon: '🚚',
        category: 'Delivery',
      ),
      Reward(
        id: 'discount_5',
        title: '5% Off Coupon',
        description: '5% discount on orders over \$25',
        pointsCost: 150,
        icon: '💰',
        category: 'Discount',
      ),
      Reward(
        id: 'discount_10',
        title: '10% Off Coupon',
        description: '10% discount on orders over \$40',
        pointsCost: 300,
        icon: '💸',
        category: 'Discount',
      ),
      Reward(
        id: 'free_drink',
        title: 'Free Drink',
        description: 'Complimentary beverage with your next order',
        pointsCost: 100,
        icon: '🥤',
        category: 'Food',
      ),
      Reward(
        id: 'birthday_bonus',
        title: 'Birthday Bonus',
        description: 'Double points on birthday month',
        pointsCost: 500,
        icon: '🎂',
        category: 'Special',
      ),
    ];
  }

  /// Get user loyalty status
  Future<LoyaltyStatus> getLoyaltyStatus(String userId) async {
    try {
      final profile = await _getUserProfile(userId);
      final currentPoints = profile.loyaltyPoints ?? 0;
      final currentLevel = profile.membershipLevel ?? MembershipLevel.bronze;

      final nextLevel = _getNextLevel(currentLevel);
      final pointsToNextLevel = nextLevel != null
          ? max(0, _levelThresholds[nextLevel]! - currentPoints)
          : 0;

      final progress = nextLevel != null
          ? (currentPoints - _levelThresholds[currentLevel]!) /
            (_levelThresholds[nextLevel]! - _levelThresholds[currentLevel]!)
          : 1.0;

      return LoyaltyStatus(
        currentPoints: currentPoints,
        currentLevel: currentLevel,
        nextLevel: nextLevel,
        pointsToNextLevel: pointsToNextLevel,
        progress: progress.clamp(0.0, 1.0),
        benefits: _levelBenefits[currentLevel] ?? {},
      );
    } catch (e) {
      throw AppException.firestore('Failed to get loyalty status', originalError: e);
    }
  }

  /// Get points transaction history
  Future<List<PointsTransaction>> getTransactionHistory(String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final data = await FirebaseService.getData('userLoyalty/$userId/transactions');
      if (data == null) return [];

      final transactions = data['transactions'] as List?;
      if (transactions == null) return [];

      final allTransactions = transactions
          .map((t) => PointsTransaction.fromJson(t))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // Apply pagination
      if (offset >= allTransactions.length) return [];
      final endIndex = min(offset + limit, allTransactions.length);

      return allTransactions.sublist(offset, endIndex);
    } catch (e) {
      return [];
    }
  }

  /// Get level benefits
  Map<String, dynamic> getLevelBenefits(MembershipLevel level) {
    return _levelBenefits[level] ?? _levelBenefits[MembershipLevel.bronze]!;
  }

  /// Calculate level based on points
  MembershipLevel _calculateLevel(int points) {
    if (points >= _levelThresholds[MembershipLevel.platinum]!) {
      return MembershipLevel.platinum;
    } else if (points >= _levelThresholds[MembershipLevel.gold]!) {
      return MembershipLevel.gold;
    } else if (points >= _levelThresholds[MembershipLevel.silver]!) {
      return MembershipLevel.silver;
    } else {
      return MembershipLevel.bronze;
    }
  }

  /// Get next level
  MembershipLevel? _getNextLevel(MembershipLevel currentLevel) {
    switch (currentLevel) {
      case MembershipLevel.bronze:
        return MembershipLevel.silver;
      case MembershipLevel.silver:
        return MembershipLevel.gold;
      case MembershipLevel.gold:
        return MembershipLevel.platinum;
      case MembershipLevel.platinum:
        return null;
    }
  }

  /// Get user profile (helper)
  Future<UserProfile> _getUserProfile(String userId) async {
    final data = await FirebaseService.getData('userProfiles/$userId');
    if (data == null) {
      throw AppException.validation('User profile not found');
    }
    return UserProfile.fromFirebase(data, userId);
  }

  /// Update user points and level
  Future<void> _updateUserPoints(String userId, int points, MembershipLevel level) async {
    await FirebaseService.updateData('userProfiles/$userId', {
      'loyaltyPoints': points,
      'membershipLevel': level.name,
      'lastPointsUpdate': DateTime.now().toIso8601String(),
    });
  }

  /// Add points transaction
  Future<void> _addPointsTransaction(String userId, int points, String reason, int balanceAfter) async {
    final transaction = PointsTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      points: points,
      reason: reason,
      balanceAfter: balanceAfter,
      timestamp: DateTime.now(),
    );

    final data = await FirebaseService.getData('userLoyalty/$userId/transactions');
    final transactions = (data?['transactions'] as List?) ?? [];

    transactions.add(transaction.toJson());

    // Keep only last 100 transactions
    if (transactions.length > 100) {
      transactions.removeRange(0, transactions.length - 100);
    }

    await FirebaseService.setData('userLoyalty/$userId/transactions', {
      'transactions': transactions,
      'lastUpdated': DateTime.now().toIso8601String(),
    });
  }

  /// Handle level up celebration
  Future<void> _handleLevelUp(String userId, MembershipLevel oldLevel, MembershipLevel newLevel) async {
    try {
      // Add level up bonus points
      final bonusPoints = _levelBenefits[newLevel]!['birthdayBonus'] as int;
      await addPoints(userId, bonusPoints, 'Level up bonus: ${newLevel.name}');

      // TODO: Send level up notification
      if (kDebugMode) {
        print('🎉 Level up! $userId reached ${newLevel.name} (bonus: $bonusPoints points)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to process level up: $e');
      }
    }
  }

  /// Get leaderboard (top users by points)
  Future<List<LoyaltyLeaderboardEntry>> getLeaderboard({int limit = 10}) async {
    try {
      // This would require a more complex query in a real implementation
      // For now, return mock data
      return [
        LoyaltyLeaderboardEntry(
          userId: 'user1',
          displayName: 'Sarah Chen',
          points: 3250,
          level: MembershipLevel.platinum,
        ),
        LoyaltyLeaderboardEntry(
          userId: 'user2',
          displayName: 'Mike Johnson',
          points: 2890,
          level: MembershipLevel.platinum,
        ),
        // Add more mock entries...
      ];
    } catch (e) {
      return [];
    }
  }
}

/// Loyalty status data
class LoyaltyStatus {
  final int currentPoints;
  final MembershipLevel currentLevel;
  final MembershipLevel? nextLevel;
  final int pointsToNextLevel;
  final double progress;
  final Map<String, dynamic> benefits;

  LoyaltyStatus({
    required this.currentPoints,
    required this.currentLevel,
    this.nextLevel,
    required this.pointsToNextLevel,
    required this.progress,
    required this.benefits,
  });
}

/// Points transaction model
class PointsTransaction {
  final String id;
  final int points;
  final String reason;
  final int balanceAfter;
  final DateTime timestamp;

  PointsTransaction({
    required this.id,
    required this.points,
    required this.reason,
    required this.balanceAfter,
    required this.timestamp,
  });

  factory PointsTransaction.fromJson(Map<String, dynamic> json) {
    return PointsTransaction(
      id: json['id'] ?? '',
      points: json['points'] ?? 0,
      reason: json['reason'] ?? '',
      balanceAfter: json['balanceAfter'] ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'points': points,
      'reason': reason,
      'balanceAfter': balanceAfter,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Reward model
class Reward {
  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final String icon;
  final String category;

  Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.icon,
    required this.category,
  });
}

/// Leaderboard entry
class LoyaltyLeaderboardEntry {
  final String userId;
  final String displayName;
  final int points;
  final MembershipLevel level;

  LoyaltyLeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.points,
    required this.level,
  });
}
