import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../models/user_profile.dart';

class UserProfileService {
  static const String _profilesPath = 'userProfiles';
  
  // Save user profile to Firebase
  static Future<void> saveUserProfile(UserProfile profile) async {
    try {
      await FirebaseService.setData(
        '$_profilesPath/${profile.uid}',
        profile.toFirebase(),
      );
      
      if (kDebugMode) {
        print('✅ User profile saved successfully for: ${profile.email}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error saving user profile: $e');
      rethrow;
    }
  }

  // Load user profile from Firebase
  static Future<UserProfile?> loadUserProfile(String userId) async {
    try {
      final data = await FirebaseService.getData('$_profilesPath/$userId');
      
      if (data != null) {
        final profile = UserProfile.fromFirebase(data, userId);
        
        if (kDebugMode) {
          print('✅ User profile loaded successfully for: $userId');
        }
        
        return profile;
      } else {
        if (kDebugMode) {
          print('ℹ️ No profile found for user: $userId');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error loading user profile: $e');
      return null;
    }
  }

  // Create initial profile for new user
  static Future<UserProfile> createInitialProfile({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    final now = DateTime.now();
    
    final profile = UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? email.split('@')[0],
      createdAt: now,
      lastLoginAt: now,
      isProfileComplete: false,
      role: UserRole.customer, // Default role for new users
    );

    await saveUserProfile(profile);
    return profile;
  }

  // Update user profile
  static Future<void> updateProfile({
    required String userId,
    String? displayName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? photoUrl,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final currentProfile = await loadUserProfile(userId);
      
      if (currentProfile == null) {
        throw Exception('User profile not found');
      }

      final updatedProfile = currentProfile.copyWith(
        displayName: displayName,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        photoUrl: photoUrl,
        preferences: preferences,
        isProfileComplete: _checkProfileComplete(
          displayName ?? currentProfile.displayName,
          firstName ?? currentProfile.firstName,
          lastName ?? currentProfile.lastName,
          phoneNumber ?? currentProfile.phoneNumber,
          photoUrl ?? currentProfile.photoUrl,
        ),
        lastLoginAt: DateTime.now(),
      );

      await saveUserProfile(updatedProfile);
      
      if (kDebugMode) {
        print('✅ User profile updated successfully for: $userId');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error updating user profile: $e');
      rethrow;
    }
  }

  // Update user preferences
  static Future<void> updatePreferences(String userId, Map<String, dynamic> preferences) async {
    try {
      final currentProfile = await loadUserProfile(userId);
      
      if (currentProfile == null) {
        throw Exception('User profile not found');
      }

      final updatedProfile = currentProfile.copyWith(
        preferences: {...currentProfile.preferences, ...preferences},
        lastLoginAt: DateTime.now(),
      );

      await saveUserProfile(updatedProfile);
      
      if (kDebugMode) {
        print('✅ User preferences updated successfully for: $userId');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error updating user preferences: $e');
      rethrow;
    }
  }

  // Update last login time
  static Future<void> updateLastLogin(String userId) async {
    try {
      final currentProfile = await loadUserProfile(userId);
      
      if (currentProfile != null) {
        final updatedProfile = currentProfile.copyWith(
          lastLoginAt: DateTime.now(),
        );
        
        await saveUserProfile(updatedProfile);
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error updating last login: $e');
    }
  }

  // Delete user profile
  static Future<void> deleteProfile(String userId) async {
    try {
      await FirebaseService.deleteData('$_profilesPath/$userId');
      
      if (kDebugMode) {
        print('✅ User profile deleted successfully for: $userId');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error deleting user profile: $e');
      rethrow;
    }
  }

  // Check if profile is complete
  static bool _checkProfileComplete(
    String? displayName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? photoUrl,
  ) {
    return (displayName != null && displayName.isNotEmpty) &&
           (firstName != null && firstName.isNotEmpty) &&
           (lastName != null && lastName.isNotEmpty) &&
           (phoneNumber != null && phoneNumber.isNotEmpty);
  }

  // Get profile completion percentage
  static Future<double> getProfileCompletion(String userId) async {
    try {
      final profile = await loadUserProfile(userId);
      return profile?.completionPercentage ?? 0.0;
    } catch (e) {
      if (kDebugMode) print('❌ Error getting profile completion: $e');
      return 0.0;
    }
  }

  // Search users by display name (for admin features)
  static Future<List<UserProfile>> searchUsers(String query) async {
    try {
      // This would require a more complex Firebase query
      // For now, return empty list
      if (kDebugMode) print('ℹ️ User search not implemented yet');
      return [];
    } catch (e) {
      if (kDebugMode) print('❌ Error searching users: $e');
      return [];
    }
  }
}
