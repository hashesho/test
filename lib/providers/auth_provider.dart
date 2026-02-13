import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'address_provider.dart';

class AuthProvider extends ChangeNotifier {
  static const String _authKey = 'is_logged_in';
  static const String _userIdKey = 'user_id';
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  String? _userId;

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  String? get user => _userId;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_authKey) ?? false;
      _userId = prefs.getString(_userIdKey);
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading auth state: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> login() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = true;
      _userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setBool(_authKey, true);
      await prefs.setString(_userIdKey, _userId!);
      notifyListeners();
      
      if (kDebugMode) print('✅ User logged in successfully with ID: $_userId');
    } catch (e) {
      if (kDebugMode) print('Error saving login state: $e');
    }
  }

  Future<void> logout() async {
    try {
      _isLoggedIn = false;
      _userId = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_authKey, false);
      await prefs.remove(_userIdKey);
      notifyListeners();
      
      if (kDebugMode) print('✅ User logged out successfully');
    } catch (e) {
      if (kDebugMode) print('Error saving logout state: $e');
    }
  }

  // Method to clear addresses when user logs out (called from UI)
  Future<void> clearAddressesOnLogout(BuildContext context) async {
    try {
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      await addressProvider.onUserSignOut();
    } catch (e) {
      if (kDebugMode) print('Error clearing addresses on logout: $e');
    }
  }
}
