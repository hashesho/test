import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/user_profile_service.dart';
import '../services/firebase_service.dart';

class UserProfileProvider extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  bool get hasProfile => _userProfile != null;
  bool get isProfileComplete => _userProfile?.isProfileComplete ?? false;
  double get completionPercentage => _userProfile?.completionPercentage ?? 0.0;

  // Load user profile
  Future<void> loadUserProfile() async {
    final userId = FirebaseService.currentUserId;
    
    if (userId == null) {
      _error = 'User not logged in';
      notifyListeners();
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _userProfile = await UserProfileService.loadUserProfile(userId);
      
      if (_userProfile == null) {
        // Create initial profile if not found
        final email = await _getUserEmail();
        if (email != null) {
          _userProfile = await UserProfileService.createInitialProfile(
            uid: userId,
            email: email,
          );
        }
      }
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user profile: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update profile information
  Future<void> updateProfile({
    String? displayName,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    if (_userProfile == null) {
      _setError('No profile loaded');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      await UserProfileService.updateProfile(
        userId: _userProfile!.uid,
        displayName: displayName,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        photoUrl: photoUrl,
      );

      // Reload profile to get updated data
      await loadUserProfile();
    } catch (e) {
      _setError('Failed to update profile: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update user preferences
  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    if (_userProfile == null) {
      _setError('No profile loaded');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      await UserProfileService.updatePreferences(
        _userProfile!.uid,
        preferences,
      );

      // Update local preferences without full reload
      _userProfile = _userProfile!.copyWith(
        preferences: {..._userProfile!.preferences, ...preferences},
      );
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to update preferences: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update profile picture
  Future<void> updateProfilePicture(String photoUrl) async {
    await updateProfile(photoUrl: photoUrl);
  }

  // Update last login time
  Future<void> updateLastLogin() async {
    final userId = FirebaseService.currentUserId;
    
    if (userId != null) {
      try {
        await UserProfileService.updateLastLogin(userId);
      } catch (e) {
        if (kDebugMode) print('Error updating last login: $e');
      }
    }
  }

  // Create initial profile for new user
  Future<void> createInitialProfile({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _userProfile = await UserProfileService.createInitialProfile(
        uid: uid,
        email: email,
        displayName: displayName,
      );
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to create initial profile: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Clear profile (for logout)
  void clearProfile() {
    _userProfile = null;
    _error = null;
    notifyListeners();
  }

  // Check if user has completed onboarding
  bool get hasCompletedOnboarding {
    return _userProfile?.isProfileComplete ?? false;
  }

  // Get user's full name
  String get userFullName {
    return _userProfile?.fullName ?? 'User';
  }

  // Get user's display name
  String get userDisplayName {
    return _userProfile?.displayName ?? _userProfile?.email.split('@')[0] ?? 'User';
  }

  // Get user's email
  String get userEmail {
    return _userProfile?.email ?? '';
  }

  // Get user's phone number
  String? get userPhoneNumber {
    return _userProfile?.phoneNumber;
  }

  // Get user's photo URL
  String? get userPhotoUrl {
    return _userProfile?.photoUrl;
  }

  // Check if user has basic info
  bool get hasBasicInfo {
    return _userProfile?.hasBasicInfo ?? false;
  }

  // Check if user has contact info
  bool get hasContactInfo {
    return _userProfile?.hasContactInfo ?? false;
  }

  // Get profile completion message
  String get completionMessage {
    final percentage = completionPercentage;
    if (percentage == 1.0) {
      return 'Profile complete! 🎉';
    } else if (percentage >= 0.75) {
      return 'Almost there! Just a few more details.';
    } else if (percentage >= 0.5) {
      return 'Good progress! Add more details to complete your profile.';
    } else if (percentage >= 0.25) {
      return 'Let\'s get your profile set up!';
    } else {
      return 'Complete your profile to get the best experience.';
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Get user email from AuthProvider or Firebase
  Future<String?> _getUserEmail() async {
    // This would typically come from AuthProvider
    // For now, we'll use a placeholder
    return FirebaseService.currentUser?['email'];
  }
}
