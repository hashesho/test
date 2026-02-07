import 'dart:convert';
import 'package:http/http.dart' as http;

/// Admin Setup Helper
/// Creates initial admin user without security restrictions
class AdminSetupHelper {
  static const String _apiKey = 'AIzaSyCmu3Qi0gRCyAenVuZEnXF7SaTarhnG-_k';
  static const String _projectId = 'laqily-404f2';

  /// Create admin user using Firebase Auth REST API
  static Future<Map<String, dynamic>> createAdminUser() async {
    print('🔑 Creating admin user...');
    
    // Step 1: Create user in Firebase Auth
    final authUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$_apiKey');
    
    try {
      final authResponse = await http.post(
        authUrl,
        body: json.encode({
          'email': 'ee@ee.com',
          'password': 'Admin123!@#',
          'returnSecureToken': true,
        }),
      );
      
      final authData = json.decode(authResponse.body);
      
      if (authData['idToken'] != null) {
        print('✅ Admin user created in Firebase Auth');
        
        // Step 2: Set custom claims for admin role
        await _setAdminClaims(authData['idToken'], authData['localId']);
        
        // Step 3: Create user profile in Firestore
        await _createAdminProfile(authData['localId']);
        
        return {
          'success': true,
          'message': 'Admin user created successfully',
          'userId': authData['localId'],
          'email': 'ee@ee.com',
          'password': 'Admin123!@#',
        };
      } else {
        throw Exception('Failed to create admin user: ${authData['error']['message']}');
      }
    } catch (e) {
      print('❌ Error creating admin user: $e');
      throw Exception('Failed to create admin user: $e');
    }
  }

  /// Set admin custom claims
  static Future<void> _setAdminClaims(String idToken, String userId) async {
    print('👑 Setting admin custom claims...');
    
    try {
      final claimsUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:update?key=$_apiKey');
      
      final response = await http.post(
        claimsUrl,
        body: json.encode({
          'idToken': idToken,
          'customAttributes': json.encode({
            'role': 'admin',
            'admin': true,
            'permissions': ['users', 'restaurants', 'orders', 'reviews', 'settings']
          }),
        }),
      );
      
      if (response.statusCode == 200) {
        print('✅ Admin claims set successfully');
      } else {
        print('❌ Failed to set admin claims: ${response.body}');
      }
    } catch (e) {
      print('❌ Error setting admin claims: $e');
    }
  }

  /// Create admin profile in Firestore
  static Future<void> _createAdminProfile(String userId) async {
    print('📝 Creating admin profile in Firestore...');
    
    final profileUrl = Uri.parse('https://firestore.googleapis.com/v1/projects/$_projectId/databases/laqily/documents/userProfiles/$userId?key=$_apiKey');
    
    final profileData = {
      'fields': {
        'uid': {'stringValue': userId},
        'email': {'stringValue': 'ee@ee.com'},
        'role': {'stringValue': 'admin'},
        'displayName': {'stringValue': 'System Administrator'},
        'firstName': {'stringValue': 'Admin'},
        'lastName': {'stringValue': 'User'},
        'phoneNumber': {'stringValue': '+1234567892'},
        'isProfileComplete': {'booleanValue': true},
        'isVerified': {'booleanValue': true},
        'isActive': {'booleanValue': true},
        'createdAt': {'stringValue': DateTime.now().toIso8601String()},
        'lastLoginAt': {'stringValue': DateTime.now().toIso8601String()},
        'adminLevel': {'stringValue': 'super_admin'},
        'adminPermissions': {
          'arrayValue': {
            'values': [
              {'stringValue': 'users'},
              {'stringValue': 'restaurants'},
              {'stringValue': 'orders'},
              {'stringValue': 'reviews'},
              {'stringValue': 'settings'},
            ]
          }
        },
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
    
    try {
      final response = await http.patch(profileUrl, body: json.encode(profileData));
      
      if (response.statusCode == 200) {
        print('✅ Admin profile created in Firestore');
      } else {
        print('❌ Failed to create admin profile: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('❌ Error creating admin profile: $e');
      throw Exception('Failed to create admin profile: $e');
    }
  }

  /// Test admin login
  static Future<Map<String, dynamic>> testAdminLogin() async {
    print('🔐 Testing admin login...');
    
    final loginUrl = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey');
    
    try {
      final response = await http.post(
        loginUrl,
        body: json.encode({
          'email': 'admin@example.com',
          'password': 'Admin123!@#',
          'returnSecureToken': true,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (data['idToken'] != null) {
        print('✅ Admin login successful!');
        return {
          'success': true,
          'message': 'Login successful',
          'userId': data['localId'],
          'idToken': data['idToken'],
        };
      } else {
        print('❌ Admin login failed: ${data['error']['message']}');
        return {
          'success': false,
          'message': data['error']['message'],
        };
      }
    } catch (e) {
      print('❌ Login error: $e');
      return {
        'success': false,
        'message': 'Login failed: $e',
      };
    }
  }
}
