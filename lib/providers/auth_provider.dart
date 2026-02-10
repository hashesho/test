import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'address_provider.dart';
import '../utils/state_sync_manager.dart';

class AuthProvider extends ChangeNotifier {
  static const String _authKey = 'is_logged_in';
  bool _isLoggedIn = false;
  bool _isInitialized = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLoggedIn = prefs.getBool(_authKey) ?? false;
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
      await prefs.setBool(_authKey, true);
      notifyListeners();
      
      if (kDebugMode) print('✅ User logged in successfully');
    } catch (e) {
      if (kDebugMode) print('Error saving login state: $e');
    }
  }

  Future<void> logout() async {
    try {
      _isLoggedIn = false;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_authKey, false);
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
      
      // Use StateSyncManager for comprehensive state sync
      StateSyncManager.onUserLogout(context);
      
      if (kDebugMode) print('✅ State synchronization completed on logout');
    } catch (e) {
      if (kDebugMode) print('Error clearing addresses on logout: $e');
    }
  }
}
