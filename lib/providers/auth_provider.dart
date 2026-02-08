import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'address_provider.dart';

class AuthProvider extends ChangeNotifier {
  static const String _authKey = 'is_logged_in';
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  final AddressProvider? _addressProvider;

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;

  AuthProvider({AddressProvider? addressProvider}) : _addressProvider = addressProvider {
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
    } catch (e) {
      if (kDebugMode) print('Error saving login state: $e');
    }
  }

  Future<void> logout() async {
    try {
      _isLoggedIn = false;
      
      // Clear addresses when user logs out
      if (_addressProvider != null) {
        await _addressProvider!.onUserSignOut();
      }
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_authKey, false);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error saving logout state: $e');
    }
  }
}
