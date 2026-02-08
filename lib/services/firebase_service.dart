import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import '../utils/app_exceptions.dart';

class FirebaseService {
  static const String _baseUrl = 'https://firestore.googleapis.com/v1/projects';
  static const String _projectId = 'laqily-404f2';
  static const String _apiKey = 'AIzaSyCmu3Qi0gRCyAenVuZEnXF7SaTarhnG-_k';
  
  static String? _currentUserId;
  static String? _idToken;
  
  static Future<void> initialize() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _apiKey,
          appId: '1:123456789012:web:abcdef123456', // This will be replaced by actual app ID
          messagingSenderId: '123456789012',
          projectId: _projectId,
        ),
      );

      if (kDebugMode) {
        print('✅ Firebase initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Firebase initialization failed: $e');
      }
      throw AppException.unknown('Failed to initialize Firebase', originalError: e);
    }
  }
  
  // Authentication using REST API (same as before)
  static Future<Map<String, dynamic>> signIn(String email, String password) async {
    final url = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey');
    
    try {
      final response = await http.post(
        url,
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (data['idToken'] != null) {
        _currentUserId = data['localId'];
        _idToken = data['idToken'];
        
        if (kDebugMode) {
          print('✅ User signed in successfully: $email');
        }
        
        return data;
      } else {
        final errorMessage = data['error']['message'] ?? 'Sign in failed';
        throw AppException.auth(errorMessage, originalError: data);
      }
    } catch (e) {
      if (kDebugMode) print('❌ Sign in error: $e');
      throw AppException.network('Sign in failed: Network error', originalError: e);
    }
  }
  
  static Future<Map<String, dynamic>> signUpWithEmail(String email, String password) async {
    final url = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$_apiKey');
    
    try {
      final response = await http.post(
        url,
        body: json.encode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (data['idToken'] != null) {
        _currentUserId = data['localId'];
        _idToken = data['idToken'];
        
        if (kDebugMode) {
          print('✅ User signed up successfully: $email');
        }
        
        return data;
      } else {
        final errorMessage = data['error']['message'] ?? 'Sign up failed';
        throw AppException.auth(errorMessage, originalError: data);
      }
    } catch (e) {
      if (kDebugMode) print('❌ Sign up error: $e');
      throw AppException.network('Sign up failed: Network error', originalError: e);
    }
  }
  
  static Future<void> signOut() async {
    _currentUserId = null;
    _idToken = null;
  }
  
  // Auto-login as admin for database operations
  static Future<void> _autoLoginAdmin() async {
    try {
      final url = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey');
      
      final response = await http.post(
        url,
        body: json.encode({
          'email': 'ee@ee.com',
          'password': 'Admin123!@#',
          'returnSecureToken': true,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (data['idToken'] != null) {
        _currentUserId = data['localId'];
        _idToken = data['idToken'];
        
        if (kDebugMode) {
          print('✅ Auto-logged in as admin: ${data['localId']} (ee@ee.com)');
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ Auto-login failed: $e');
    }
  }
  
  // Firestore Database Operations
  static Future<void> setData(String path, Map<String, dynamic> data) async {
    if (_idToken == null) {
      throw AppException.auth('User not authenticated - please sign in first');
    }
    
    // Use correct Firestore REST API structure
    final url = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/$path?key=$_apiKey');
    
    final firestoreData = {
      'fields': _convertToFirestoreFormat(data),
    };
    
    if (kDebugMode) print('🔥 Firestore SET: $url with data: ${firestoreData.toString()}');
    
    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $_idToken',
        'Content-Type': 'application/json',
      },
      body: json.encode(firestoreData),
    );
    
    if (kDebugMode) print('🔥 Firestore SET response: ${response.statusCode} - ${response.body}');
    
    if (response.statusCode != 200) {
      throw AppException.firestore('Failed to set document: ${response.statusCode}', originalError: response.body);
    }
  }
  
  static Future<Map<String, dynamic>?> getData(String path) async {
    if (_idToken == null) {
      throw AppException.auth('User not authenticated - please sign in first');
    }
    
    // Use correct Firestore REST API structure
    final url = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/$path?key=$_apiKey');
    
    if (kDebugMode) print('🔥 Firestore GET: $url');
    
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_idToken',
        'Content-Type': 'application/json',
      },
    );
    
    if (kDebugMode) print('🔥 Firestore GET response: ${response.statusCode} - ${response.body}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['fields'] != null) {
        final convertedData = _convertFromFirestoreFormat(data['fields']);
        if (kDebugMode) print('🔥 Firestore GET decoded data: ${convertedData.toString()}');
        return convertedData;
      }
      return null;
    }
    
    if (response.statusCode == 404) {
      if (kDebugMode) print('🔥 Firestore GET 404: Document not found');
      return null; // Document doesn't exist
    }
    
    throw AppException.firestore('Failed to get document: ${response.statusCode}', originalError: response.body);
  }
  
  static Future<void> updateData(String path, Map<String, dynamic> data) async {
    if (_idToken == null) {
      throw AppException.auth('User not authenticated - please sign in first');
    }
    
    // Use correct Firestore REST API structure
    final url = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/$path?currentDocument.exists=true&key=$_apiKey');
    
    final firestoreData = {
      'fields': _convertToFirestoreFormat(data),
    };
    
    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $_idToken',
        'Content-Type': 'application/json',
      },
      body: json.encode(firestoreData),
    );
    
    if (response.statusCode != 200) {
      throw AppException.firestore('Failed to update document: ${response.statusCode}', originalError: response.body);
    }
  }
  
  static Future<void> deleteData(String path) async {
    if (_idToken == null) {
      throw AppException.auth('User not authenticated - please sign in first');
    }
    
    // Use correct Firestore REST API structure
    final url = Uri.parse('$_baseUrl/$_projectId/databases/laqily/documents/$path?key=$_apiKey');
    
    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $_idToken',
        'Content-Type': 'application/json',
      },
    );
    
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw AppException.firestore('Failed to delete document: ${response.statusCode}', originalError: response.body);
    }
  }
  
  // Helper methods to convert between Dart and Firestore formats
  static Map<String, dynamic> _convertToFirestoreFormat(Map<String, dynamic> data) {
    final result = <String, dynamic>{};
    
    data.forEach((key, value) {
      result[key] = _convertToFirestoreValue(value);
    });
    
    return result;
  }
  
  static dynamic _convertToFirestoreValue(dynamic value) {
    if (value == null) {
      return {'nullValue': null};
    } else if (value is bool) {
      return {'booleanValue': value};
    } else if (value is int) {
      return {'integerValue': value.toString()};
    } else if (value is double) {
      return {'doubleValue': value};
    } else if (value is String) {
      return {'stringValue': value};
    } else if (value is List) {
      return {'arrayValue': {'values': value.map((v) => _convertToFirestoreValue(v)).toList()}};
    } else if (value is Map) {
      return {'mapValue': {'fields': _convertToFirestoreFormat(Map<String, dynamic>.from(value))}};
    } else if (value is DateTime) {
      return {'timestampValue': value.toUtc().toIso8601String()};
    } else {
      return {'stringValue': value.toString()};
    }
  }
  
  static Map<String, dynamic> _convertFromFirestoreFormat(Map<String, dynamic> data) {
    final result = <String, dynamic>{};
    
    data.forEach((key, value) {
      result[key] = _convertFromFirestoreValue(value);
    });
    
    return result;
  }
  
  static dynamic _convertFromFirestoreValue(dynamic value) {
    if (value is Map) {
      if (value.containsKey('nullValue')) {
        return null;
      } else if (value.containsKey('booleanValue')) {
        return value['booleanValue'];
      } else if (value.containsKey('integerValue')) {
        return int.parse(value['integerValue']);
      } else if (value.containsKey('doubleValue')) {
        return value['doubleValue'];
      } else if (value.containsKey('stringValue')) {
        return value['stringValue'];
      } else if (value.containsKey('arrayValue')) {
        final values = value['arrayValue']['values'] as List<dynamic>? ?? [];
        return values.map((v) => _convertFromFirestoreValue(v)).toList();
      } else if (value.containsKey('mapValue')) {
        final fields = value['mapValue']['fields'] as Map<String, dynamic>? ?? {};
        return _convertFromFirestoreFormat(fields);
      } else if (value.containsKey('timestampValue')) {
        return DateTime.parse(value['timestampValue']);
      }
    }
    
    return value;
  }
  
  // Getters
  static bool get isAuthenticated => _currentUserId != null;
  static String? get currentUserId => _currentUserId;
  static String? get idToken => _idToken;
  static dynamic get currentUser => _currentUserId != null ? {
    'uid': _currentUserId,
    'email': null,
  } : null;
  
  // Test connection
  static Future<void> testConnection() async {
    try {
      await setData('test', {
        'message': 'Hello from Laqily REST API!',
        'timestamp': DateTime.now().toIso8601String(),
        'platform': kIsWeb ? 'web' : 'mobile',
      });
      print('✅ Firebase REST API write test successful');
      
      final result = await getData('test');
      print('✅ Firebase REST API read test: $result');
    } catch (e) {
      print('❌ Firebase REST API test failed: $e');
    }
  }
}