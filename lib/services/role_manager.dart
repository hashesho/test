import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import 'auth_service.dart';

/// 🎭 ROLE MANAGER - Manages User Roles and Permissions
class RoleManager {
  static const String _apiKey = 'AIzaSyCmu3Qi0gRCyAenVuZEnXF7SaTarhnG-_k';
  static const String _projectId = 'laqily-404f2';
  static const String _baseUrl = 'https://firestore.googleapis.com/v1';

  /// 🔄 UPDATE USER ROLE IN FIRESTORE AND SYNC TO AUTH
  static Future<bool> updateUserRole(String userId, UserRole newRole, {Map<String, dynamic>? additionalData}) async {
    try {
      // Step 1: Update role in Firestore
      await _updateFirestoreRole(userId, newRole, additionalData);
      
      // Step 2: If it's current user, refresh their session
      if (AuthService.currentUserId == userId) {
        await AuthService.refreshUserRole();
      }
      
      if (kDebugMode) {
        print('✅ User role updated: $userId → ${newRole.displayName}');
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) print('❌ Failed to update user role: $e');
      return false;
    }
  }

  /// 📝 UPDATE ROLE IN FIRESTORE
  static Future<void> _updateFirestoreRole(String userId, UserRole newRole, Map<String, dynamic>? additionalData) async {
    final profileUrl = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/userProfiles/$userId?key=$_apiKey');
    
    Map<String, dynamic> updateData = {
      'fields': {
        'role': {'stringValue': newRole.name},
        'updatedAt': {'stringValue': DateTime.now().toIso8601String()},
      }
    };

    // Add role-specific data
    switch (newRole) {
      case UserRole.admin:
        updateData['fields'].addAll({
          'adminLevel': {'stringValue': additionalData?['adminLevel'] ?? 'super_admin'},
          'department': {'stringValue': additionalData?['department'] ?? 'system'},
          'adminPermissions': {
            'arrayValue': {
              'values': (additionalData?['permissions'] ?? ['users', 'restaurants', 'orders', 'reviews', 'settings'])
                  .map((p) => {'stringValue': p})
                  .toList()
            }
          },
        });
        break;
        
      case UserRole.owner:
        updateData['fields'].addAll({
          'ownedRestaurantId': {'stringValue': additionalData?['restaurantId']},
          'restaurantStatus': {'stringValue': additionalData?['restaurantStatus'] ?? 'pending'},
          'businessLicense': {'stringValue': additionalData?['businessLicense']},
          'taxId': {'stringValue': additionalData?['taxId']},
          'businessAddress': {'stringValue': additionalData?['businessAddress']},
          'businessPhone': {'stringValue': additionalData?['businessPhone']},
        });
        break;
        
      case UserRole.customer:
        updateData['fields'].addAll({
          'loyaltyPoints': {'integerValue': additionalData?['loyaltyPoints']?.toString() ?? '0'},
          'membershipLevel': {'stringValue': additionalData?['membershipLevel'] ?? 'bronze'},
          'orderHistory': {
            'mapValue': {
              'fields': {
                'totalOrders': {'integerValue': '0'},
                'totalSpent': {'doubleValue': 0.0},
              }
            }
          },
        });
        break;
    }

    final response = await http.patch(
      profileUrl,
      headers: {
        'Authorization': 'Bearer ${AuthService.currentToken}',
        'Content-Type': 'application/json',
      },
      body: json.encode(updateData),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update Firestore role: ${response.body}');
    }
  }

  /// 🎯 PROMOTE USER TO ADMIN
  static Future<bool> promoteToAdmin(String userId, {String adminLevel = 'super_admin'}) async {
    return await updateUserRole(
      userId,
      UserRole.admin,
      additionalData: {
        'adminLevel': adminLevel,
        'department': 'system',
        'permissions': ['users', 'restaurants', 'orders', 'reviews', 'settings'],
      },
    );
  }

  /// 🏪 PROMOTE USER TO OWNER
  static Future<bool> promoteToOwner(String userId, String restaurantId, {
    String restaurantStatus = 'pending',
    String? businessLicense,
    String? taxId,
    String? businessAddress,
    String? businessPhone,
  }) async {
    return await updateUserRole(
      userId,
      UserRole.owner,
      additionalData: {
        'restaurantId': restaurantId,
        'restaurantStatus': restaurantStatus,
        'businessLicense': businessLicense,
        'taxId': taxId,
        'businessAddress': businessAddress,
        'businessPhone': businessPhone,
      },
    );
  }

  /// 🛒 DEMOTE TO CUSTOMER
  static Future<bool> demoteToCustomer(String userId, {
    int loyaltyPoints = 0,
    String membershipLevel = 'bronze',
  }) async {
    return await updateUserRole(
      userId,
      UserRole.customer,
      additionalData: {
        'loyaltyPoints': loyaltyPoints,
        'membershipLevel': membershipLevel,
      },
    );
  }

  /// 📋 GET ALL USERS BY ROLE
  static Future<List<UserProfile>> getUsersByRole(UserRole role) async {
    try {
      final queryUrl = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/userProfiles:runQuery?key=$_apiKey');
      
      final response = await http.post(
        queryUrl,
        headers: {
          'Authorization': 'Bearer ${AuthService.currentToken}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'structuredQuery': {
            'where': {
              'fieldFilter': {
                'field': {'fieldPath': 'role'},
                'op': 'EQUAL',
                'value': {'stringValue': role.name},
              },
            },
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final documents = data['documents'] ?? [];
        
        return documents.map((doc) {
          final fields = doc['fields'] ?? {};
          return UserProfile.fromFirebase(fields);
        }).toList();
      } else {
        throw Exception('Failed to query users by role: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error getting users by role: $e');
      return [];
    }
  }

  /// 🔍 CHECK USER ROLE FROM FIRESTORE
  static Future<UserRole?> getUserRole(String userId) async {
    try {
      final profileUrl = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/userProfiles/$userId?key=$_apiKey');
      
      final response = await http.get(
        profileUrl,
        headers: {
          'Authorization': 'Bearer ${AuthService.currentToken}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final fields = data['fields'] ?? {};
        final roleString = fields['role']?['stringValue'];
        
        if (roleString != null) {
          return UserRole.values.firstWhere(
            (role) => role.name == roleString,
            orElse: () => UserRole.customer,
          );
        }
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) print('❌ Error getting user role: $e');
      return null;
    }
  }

  /// 📊 GET ROLE STATISTICS
  static Future<Map<String, int>> getRoleStatistics() async {
    try {
      final stats = {
        'admin': 0,
        'owner': 0,
        'customer': 0,
      };

      for (final role in UserRole.values) {
        final users = await getUsersByRole(role);
        stats[role.name] = users.length;
      }

      return stats;
    } catch (e) {
      if (kDebugMode) print('❌ Error getting role statistics: $e');
      return {'admin': 0, 'owner': 0, 'customer': 0};
    }
  }

  /// ✅ VALIDATE ROLE PERMISSIONS
  static bool validateRolePermission(UserRole role, String action, String resource) {
    switch (role) {
      case UserRole.admin:
        return true; // Admin can do everything
        
      case UserRole.owner:
        switch (action) {
          case 'read':
            return ['restaurants', 'menuItems', 'orders', 'reviews'].contains(resource);
          case 'write':
          case 'update':
            return ['restaurants', 'menuItems'].contains(resource) && 
                   resource != 'restaurants' || resource == 'restaurants';
          case 'delete':
            return ['menuItems'].contains(resource);
          default:
            return false;
        }
        
      case UserRole.customer:
        switch (action) {
          case 'read':
            return ['restaurants', 'menuItems', 'orders', 'reviews', 'cart', 'favorites'].contains(resource);
          case 'write':
            return ['orders', 'reviews', 'cart', 'favorites', 'addresses'].contains(resource);
          case 'update':
            return ['orders', 'reviews', 'addresses'].contains(resource) && 
                   resource != 'orders' || resource == 'orders';
          case 'delete':
            return ['cart', 'favorites', 'addresses'].contains(resource);
          default:
            return false;
        }
        
      default:
        return false;
    }
  }

  /// 🔄 SYNC ALL USER ROLES TO AUTH CLAIMS
  static Future<void> syncAllRolesToAuth() async {
    try {
      for (final role in UserRole.values) {
        final users = await getUsersByRole(role);
        
        for (final user in users) {
          await _syncUserClaims(user);
        }
      }
      
      if (kDebugMode) {
        print('✅ All user roles synced to Auth claims');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error syncing all roles: $e');
    }
  }

  /// 🔄 SYNC INDIVIDUAL USER CLAIMS
  static Future<void> _syncUserClaims(UserProfile user) async {
    try {
      // Get fresh token for admin operations
      final adminToken = await _getAdminToken();
      if (adminToken == null) return;

      final claimsUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:update?key=$_apiKey');
      
      Map<String, dynamic> customAttributes = {};
      
      switch (user.role) {
        case UserRole.admin:
          customAttributes = {
            'role': 'admin',
            'admin': true,
            'permissions': user.adminPermissions ?? ['users', 'restaurants', 'orders', 'reviews', 'settings'],
            'adminLevel': user.adminLevel ?? 'super_admin',
          };
          break;
        case UserRole.owner:
          customAttributes = {
            'role': 'owner',
            'owner': true,
            'restaurantId': user.ownedRestaurantId,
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
      
      await http.post(
        claimsUrl,
        body: json.encode({
          'localId': user.uid,
          'customAttributes': json.encode(customAttributes),
        }),
      );
      
    } catch (e) {
      if (kDebugMode) print('❌ Error syncing user claims for ${user.uid}: $e');
    }
  }

  /// 🔑 GET ADMIN TOKEN FOR SYSTEM OPERATIONS
  static Future<String?> _getAdminToken() async {
    try {
      final response = await http.post(
        Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey'),
        body: json.encode({
          'email': 'ee@ee.com',
          'password': 'Admin123!@#',
          'returnSecureToken': true,
        }),
      );
      
      final data = json.decode(response.body);
      return data['idToken'];
    } catch (e) {
      if (kDebugMode) print('❌ Error getting admin token: $e');
      return null;
    }
  }
}
