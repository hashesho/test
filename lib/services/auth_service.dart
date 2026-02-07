import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

/// 🔗 AUTH SERVICE - Connects Firebase Auth with Firestore Roles
class AuthService {
  static const String _apiKey = 'AIzaSyCmu3Qi0gRCyAenVuZEnXF7SaTarhnG-_k';
  static const String _projectId = 'laqily-404f2';
  static const String _baseUrl = 'https://firestore.googleapis.com/v1';
  
  static String? _idToken;
  static String? _currentUserId;
  static UserProfile? _currentUserProfile;

  /// 🔐 SIGN IN WITH ROLE SYNC
  static Future<Map<String, dynamic>> signInWithEmailAndPassword(String email, String password) async {
    try {
      // Step 1: Sign in with Firebase Auth
      final authUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey');
      
      final authResponse = await http.post(
        authUrl,
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
      );
      
      final authData = json.decode(authResponse.body);
      
      if (authData['idToken'] != null) {
        _idToken = authData['idToken'];
        _currentUserId = authData['localId'];
        
        if (kDebugMode) {
          print('✅ Firebase Auth successful: ${authData['email']}');
        }
        
        // Step 2: Get user profile with role from Firestore
        await _syncUserRole();
        
        // Step 3: Set custom claims based on Firestore role
        await _setCustomClaims();
        
        return {
          'success': true,
          'user': {
            'uid': _currentUserId,
            'email': authData['email'],
            'idToken': _idToken,
            'role': _currentUserProfile?.role?.displayName,
            'profile': _currentUserProfile,
          }
        };
      } else {
        throw Exception(authData['error']['message'] ?? 'Authentication failed');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Sign in error: $e');
      throw Exception('Authentication failed: $e');
    }
  }

  /// 🔄 SYNC USER ROLE FROM FIRESTORE
  static Future<void> _syncUserRole() async {
    if (_currentUserId == null) return;
    
    try {
      final profileUrl = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/userProfiles/$_currentUserId?key=$_apiKey');
      
      final response = await http.get(
        profileUrl,
        headers: {
          'Authorization': 'Bearer $_idToken',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final fields = data['fields'] ?? {};
        
        _currentUserProfile = UserProfile.fromFirebase(fields);
        
        if (kDebugMode) {
          print('✅ Role synced from Firestore: ${_currentUserProfile?.role?.displayName}');
        }
      } else {
        // Create default profile if not exists
        await _createDefaultProfile();
      }
    } catch (e) {
      if (kDebugMode) print('❌ Role sync error: $e');
      // Create default profile on error
      await _createDefaultProfile();
    }
  }

  /// 🎯 SET CUSTOM CLAIMS BASED ON FIRESTORE ROLE
  static Future<void> _setCustomClaims() async {
    if (_currentUserProfile?.role == null) return;
    
    try {
      final claimsUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:update?key=$_apiKey');
      
      Map<String, dynamic> customAttributes = {};
      
      // Set role-based claims
      switch (_currentUserProfile!.role) {
        case UserRole.admin:
          customAttributes = {
            'role': 'admin',
            'admin': true,
            'permissions': ['users', 'restaurants', 'orders', 'reviews', 'settings'],
            'adminLevel': _currentUserProfile!.adminLevel ?? 'super_admin',
          };
          break;
        case UserRole.owner:
          customAttributes = {
            'role': 'owner',
            'owner': true,
            'restaurantId': _currentUserProfile!.ownedRestaurantId,
            'permissions': ['restaurant_management', 'menu_management', 'order_viewing'],
          };
          break;
        case UserRole.customer:
          customAttributes = {
            'role': 'customer',
            'customer': true,
            'permissions': ['ordering', 'reviewing', 'profile_management'],
          };
          break;
      }
      
      final response = await http.post(
        claimsUrl,
        body: json.encode({
          'idToken': _idToken,
          'customAttributes': json.encode(customAttributes),
        }),
      );
      
      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('✅ Custom claims set: ${customAttributes['role']}');
        }
      } else {
        if (kDebugMode) print('❌ Failed to set custom claims: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Custom claims error: $e');
    }
  }

  /// 👤 CREATE DEFAULT PROFILE FOR NEW USERS
  static Future<void> _createDefaultProfile() async {
    if (_currentUserId == null) return;
    
    try {
      final profileData = {
        'fields': {
          'uid': {'stringValue': _currentUserId},
          'email': {'stringValue': 'user@example.com'},
          'role': {'stringValue': 'customer'},
          'displayName': {'stringValue': 'New User'},
          'isProfileComplete': {'booleanValue': false},
          'isActive': {'booleanValue': true},
          'createdAt': {'stringValue': DateTime.now().toIso8601String()},
          'preferences': {
            'mapValue': {
              'fields': {
                'notifications': {'booleanValue': true},
                'darkMode': {'booleanValue': false},
                'language': {'stringValue': 'en'},
              }
            }
          },
        }
      };
      
      final profileUrl = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/userProfiles/$_currentUserId?key=$_apiKey');
      
      final response = await http.patch(
        profileUrl,
        headers: {
          'Authorization': 'Bearer $_idToken',
          'Content-Type': 'application/json',
        },
        body: json.encode(profileData),
      );
      
      if (response.statusCode == 200) {
        _currentUserProfile = UserProfile(
          uid: _currentUserId!,
          email: 'user@example.com',
          role: UserRole.customer,
          displayName: 'New User',
          isProfileComplete: false,
          isActive: true,
          createdAt: DateTime.now(),
          preferences: {},
        );
        
        if (kDebugMode) {
          print('✅ Default profile created with customer role');
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ Default profile creation error: $e');
    }
  }

  /// 🔄 REFRESH USER TOKENS AND ROLE
  static Future<void> refreshUserRole() async {
    if (_idToken == null) return;
    
    await _syncUserRole();
    await _setCustomClaims();
  }

  /// 📋 GET CURRENT USER WITH ROLE
  static UserProfile? get currentUserProfile => _currentUserProfile;
  
  /// 🔍 GET CURRENT USER ROLE
  static UserRole? get currentUserRole => _currentUserProfile?.role;
  
  /// 🆔 GET CURRENT USER ID
  static String? get currentUserId => _currentUserId;
  
  /// 🔐 GET CURRENT TOKEN
  static String? get currentToken => _idToken;

  /// 🚪 SIGN OUT
  static Future<void> signOut() async {
    _idToken = null;
    _currentUserId = null;
    _currentUserProfile = null;
    
    if (kDebugMode) print('✅ User signed out');
  }

  /// 🎯 CHECK IF USER HAS SPECIFIC PERMISSION
  static bool hasPermission(String permission) {
    if (_currentUserProfile?.role == UserRole.admin) {
      return true; // Admin has all permissions
    }
    
    switch (_currentUserProfile?.role) {
      case UserRole.owner:
        return ['restaurant_management', 'menu_management', 'order_viewing'].contains(permission);
      case UserRole.customer:
        return ['ordering', 'reviewing', 'profile_management'].contains(permission);
      default:
        return false;
    }
  }

  /// 🏪 CHECK IF USER CAN MANAGE RESTAURANT
  static bool canManageRestaurant(String restaurantId) {
    if (_currentUserProfile?.role == UserRole.admin) return true;
    if (_currentUserProfile?.role == UserRole.owner) {
      return _currentUserProfile?.ownedRestaurantId == restaurantId;
    }
    return false;
  }

  /// 📝 CHECK IF USER CAN ACCESS ORDER
  static bool canAccessOrder(String orderUserId, String orderRestaurantId) {
    if (_currentUserProfile?.role == UserRole.admin) return true;
    if (_currentUserProfile?.role == UserRole.owner) {
      return _currentUserProfile?.ownedRestaurantId == orderRestaurantId;
    }
    if (_currentUserProfile?.role == UserRole.customer) {
      return _currentUserId == orderUserId;
    }
    return false;
  }
}
