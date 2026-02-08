import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/firebase_service.dart';
import '../services/user_profile_service.dart';
import 'cart_provider.dart';
import 'user_profile_provider.dart';
import 'address_provider.dart';

class AuthProvider extends ChangeNotifier {
  static const String _authKey = 'is_logged_in';
  static const String _userIdKey = 'user_id';
  static const String _emailKey = 'user_email';
  static const String _tokenKey = 'auth_token';
  
  // Secure storage for sensitive data (tokens)
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  String? _userId;
  String? _email;
  String? _token;
  final CartProvider? _cartProvider;
  final UserProfileProvider? _userProfileProvider;
  final AddressProvider? _addressProvider;

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  String? get userId => _userId;
  String? get email => _email;
  String? get token => _token;

  AuthProvider({
    CartProvider? cartProvider,
    UserProfileProvider? userProfileProvider,
    AddressProvider? addressProvider,
  }) : _cartProvider = cartProvider,
       _userProfileProvider = userProfileProvider,
       _addressProvider = addressProvider {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_authKey) ?? false;
      _userId = prefs.getString(_userIdKey);
      _email = prefs.getString(_emailKey);
      
      // Load token from secure storage
      _token = await _secureStorage.read(key: _tokenKey);
      
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading auth state: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Real Firebase sign in with email and password
  Future<void> signIn(String email, String password) async {
    try {
      final result = await FirebaseService.signIn(email, password);
      
      if (result['idToken'] != null) {
        _isLoggedIn = true;
        _userId = result['localId'];
        _email = email;
        _token = result['idToken'];
        
        // Save to local storage (non-sensitive data)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_authKey, true);
        await prefs.setString(_userIdKey, _userId!);
        await prefs.setString(_emailKey, _email!);
        
        // Save token to secure storage
        await _secureStorage.write(key: _tokenKey, value: _token!);
        
        notifyListeners();
        
        if (kDebugMode) {
          print('✅ User signed in successfully: $email');
        }
        
        // Load cart from Firebase after successful sign in
        if (_cartProvider != null) {
          await _cartProvider!.onUserSignIn();
        }
        
        // Load or create user profile after successful sign in
        if (_userProfileProvider != null) {
          await _userProfileProvider!.loadUserProfile();
          await _userProfileProvider!.updateLastLogin();
        }
        
        // Load addresses from Firebase after successful sign in
        if (_addressProvider != null) {
          await _addressProvider!.onUserSignIn();
        }
      } else {
        throw Exception('Sign in failed: Invalid response from Firebase');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Sign in error: $e');
      throw Exception('Sign in failed: $e');
    }
  }

  // Real Firebase sign up with email and password
  Future<void> signUp(String email, String password) async {
    try {
      final result = await FirebaseService.signUpWithEmail(email, password);
      if (result != null) {
        _isLoggedIn = true;
        _userId = result['localId'];
        _email = result['email'];
        _token = result['idToken'];
        
        // Save to local storage (non-sensitive data)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_authKey, true);
        await prefs.setString(_userIdKey, _userId!);
        await prefs.setString(_emailKey, _email!);
        
        // Save token to secure storage
        await _secureStorage.write(key: _tokenKey, value: _token!);
        
        notifyListeners();
        
        if (kDebugMode) {
          print('✅ User signed up successfully: $_email');
        }
        
        // Load cart from Firebase after successful sign up
        if (_cartProvider != null) {
          await _cartProvider!.onUserSignIn();
        }
        
        // Create user profile after successful sign up
        if (_userProfileProvider != null) {
          await _userProfileProvider!.createInitialProfile(
            uid: _userId!,
            email: _email!,
            displayName: _email!.split('@')[0],
          );
        }
        
        // Load addresses from Firebase after successful sign up
        if (_addressProvider != null) {
          await _addressProvider!.onUserSignIn();
        }
        
        // Save user profile to Firebase
        await _saveUserProfile();
      } else {
        throw Exception('Sign up failed: Invalid response from Firebase');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Sign up error: $e');
      throw Exception('Sign up failed: $e');
    }
  }

  // Save user profile to Firebase
  Future<void> _saveUserProfile() async {
    if (_userId != null && _email != null) {
      await FirebaseService.setData('users/$_userId', {
        'email': _email,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLogin': DateTime.now().toIso8601String(),
      });
    }
  }

  // Update last login time
  Future<void> _updateLastLogin() async {
    if (_userId != null) {
      await FirebaseService.updateData('users/$_userId', {
        'lastLogin': DateTime.now().toIso8601String(),
      });
    }
  }

  // Mock login for testing (keeps existing functionality)
  Future<void> login() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = true;
      await prefs.setBool(_authKey, true);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error saving login state: $e');
    }
  }

  // Logout and clear Firebase session
  Future<void> logout() async {
    try {
      // Sign out from Firebase
      await FirebaseService.signOut();
      
      // Clear local state
      _isLoggedIn = false;
      _userId = null;
      _email = null;
      _token = null;
      
      // Clear stored data
      await _secureStorage.delete(key: _tokenKey);
      
      // Clear cart when user logs out
      if (_cartProvider != null) {
        await _cartProvider!.onUserSignOut();
      }
      
      // Clear user profile when user logs out
      if (_userProfileProvider != null) {
        _userProfileProvider!.clearProfile();
      }
      
      // Clear addresses when user logs out
      if (_addressProvider != null) {
        await _addressProvider!.onUserSignOut();
      }
      
      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_authKey, false);
      await prefs.remove(_userIdKey);
      await prefs.remove(_emailKey);
      await prefs.remove(_tokenKey);
      
      notifyListeners();
      
      if (kDebugMode) {
        print('✅ User logged out successfully');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Logout error: $e');
    }
  }

  // Check if user is authenticated with Firebase
  bool get isFirebaseAuthenticated => _isLoggedIn && _token != null;
}