import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_address.dart';
import '../services/firebase_service.dart';

class AddressProvider extends ChangeNotifier {
  static const String _addressesKey = 'user_addresses';
  static const String _defaultAddressKey = 'default_address_id';
  
  List<UserAddress> _addresses = [];
  String? _defaultAddressId;

  List<UserAddress> get addresses => List.unmodifiable(_addresses);
  
  UserAddress? get defaultAddress {
    try {
      return _addresses.firstWhere((address) => address.isDefault);
    } catch (e) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  UserAddress? getAddressById(String id) {
    try {
      return _addresses.firstWhere((address) => address.id == id);
    } catch (e) {
      return null;
    }
  }

  // Firestore address methods
  Future<void> saveAddressesToFirebase() async {
    if (FirebaseService.currentUserId == null) {
      if (kDebugMode) print('❌ User not logged in, skipping Firestore save');
      return;
    }

    try {
      if (kDebugMode) print('🔥 Saving ${_addresses.length} addresses to Firestore for user: ${FirebaseService.currentUserId}');
      
      // Save each address as a separate document
      for (final address in _addresses) {
        await FirebaseService.setData(
          'users/${FirebaseService.currentUserId}/addresses/${address.id}',
          address.toFirestore(),
        );
      }
      
      // Save metadata document with default address ID
      await FirebaseService.setData(
        'users/${FirebaseService.currentUserId}/addresses/metadata',
        {
          'defaultAddressId': _defaultAddressId,
          'updatedAt': DateTime.now().toIso8601String(),
          'addressCount': _addresses.length,
        },
      );

      if (kDebugMode) print('✅ Addresses saved to Firestore successfully');
    } catch (e) {
      if (kDebugMode) print('❌ Error saving addresses to Firestore: $e');
      rethrow;
    }
  }

  Future<void> loadAddressesFromFirebase() async {
    if (FirebaseService.currentUserId == null) {
      if (kDebugMode) print('❌ User not logged in, skipping Firestore load');
      return;
    }

    try {
      final path = 'users/${FirebaseService.currentUserId}/addresses';
      if (kDebugMode) print('🔥 Loading addresses from Firestore path: $path');
      
      // Clear current addresses first
      _addresses.clear();
      
      // Load default address ID from metadata
      final metadata = await FirebaseService.getData(
        'users/${FirebaseService.currentUserId}/addresses/metadata',
      );
      
      if (metadata != null) {
        if (kDebugMode) print('✅ Address metadata found: ${metadata.toString()}');
        
        // Load default address ID from metadata
        final defaultId = metadata['defaultAddressId'];
        if (defaultId != null) {
          _defaultAddressId = defaultId;
          if (kDebugMode) print('✅ Set default address: $defaultId');
        }
      }

      if (kDebugMode) print('✅ Addresses loaded from Firestore successfully');
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Error loading addresses from Firestore: $e');
    }
  }

  // Method to call when user logs in
  Future<void> onUserSignIn() async {
    await loadAddressesFromFirebase();
  }

  // Method to call when user logs out
  Future<void> onUserSignOut() async {
    if (kDebugMode) print('🔥 Clearing addresses on sign out. Had ${_addresses.length} addresses');
    
    _addresses.clear();
    _defaultAddressId = null;
    
    if (kDebugMode) print('✅ Addresses cleared. Now have ${_addresses.length} addresses');
    
    notifyListeners();
  }

  Future<void> loadAddresses() async {
    try {
      // First try to load from Firestore if user is logged in
      if (FirebaseService.currentUserId != null) {
        await loadAddressesFromFirebase();
        return;
      }
      
      // Fallback to local storage
      final prefs = await SharedPreferences.getInstance();
      final addressesString = prefs.getString(_addressesKey);
      final defaultId = prefs.getString(_defaultAddressKey);

      if (addressesString != null && addressesString.isNotEmpty) {
        final addressesJson = _decodeAddresses(addressesString);
        _addresses = addressesJson.map((json) => UserAddress.fromJson(json)).toList();
        
        // Set default address
        if (defaultId != null) {
          _setDefaultAddressById(defaultId);
        } else if (_addresses.isNotEmpty) {
          // If no default is set, make the first one default
          await setDefaultAddress(_addresses.first.id);
        }
      }
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading addresses: $e');
    }
  }

  Future<void> addAddress(UserAddress address) async {
    try {
      _addresses.add(address);
      
      // If this is the first address or explicitly set as default, make it default
      if (_addresses.length == 1 || address.isDefault) {
        await setDefaultAddress(address.id);
      }
      
      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error adding address: $e');
      rethrow;
    }
  }

  Future<void> updateAddress(UserAddress updatedAddress) async {
    try {
      final index = _addresses.indexWhere((address) => address.id == updatedAddress.id);
      if (index != -1) {
        _addresses[index] = updatedAddress;
        
        // If updated to be default, update default
        if (updatedAddress.isDefault) {
          await setDefaultAddress(updatedAddress.id);
        }
        
        await _saveAddresses();
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Error updating address: $e');
      rethrow;
    }
  }

  Future<void> deleteAddress(String addressId) async {
    try {
      final addressToDelete = getAddressById(addressId);
      if (addressToDelete == null) return;

      _addresses.removeWhere((address) => address.id == addressId);

      // If deleted address was default, set a new default
      if (addressToDelete.isDefault && _addresses.isNotEmpty) {
        await setDefaultAddress(_addresses.first.id);
      }

      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error deleting address: $e');
      rethrow;
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    try {
      // Remove default flag from all addresses
      _addresses = _addresses.map((address) {
        return address.copyWith(isDefault: address.id == addressId);
      }).toList();

      _defaultAddressId = addressId;
      await _saveAddresses();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error setting default address: $e');
      rethrow;
    }
  }

  void _setDefaultAddressById(String addressId) {
    _addresses = _addresses.map((address) {
      return address.copyWith(isDefault: address.id == addressId);
    }).toList();
    _defaultAddressId = addressId;
  }

  // Local storage methods (fallback)
  Future<void> _saveAddresses() async {
    try {
      // Always try to save to Firestore first
      await saveAddressesToFirebase();
      
      // Also save to local storage as backup
      final prefs = await SharedPreferences.getInstance();
      
      // Save addresses
      final addressesJson = _addresses.map((address) => address.toJson()).toList();
      final addressesString = _encodeAddresses(addressesJson);
      await prefs.setString(_addressesKey, addressesString);
      
      // Save default address ID
      if (_defaultAddressId != null) {
        await prefs.setString(_defaultAddressKey, _defaultAddressId!);
      }
      
      if (kDebugMode) print('✅ Addresses saved successfully (local + Firestore)');
    } catch (e) {
      if (kDebugMode) print('❌ Error saving addresses: $e');
    }
  }

  String _encodeAddresses(List<Map<String, dynamic>> addresses) {
    return addresses.map((address) {
      return '${address['id']}|${address['nickname']}|${address['city']}|${address['neighborhood']}|${address['street']}|${address['notes']}|${address['isDefault']}|${address['createdAt']}';
    }).join(';');
  }

  List<Map<String, dynamic>> _decodeAddresses(String encoded) {
    final List<Map<String, dynamic>> result = [];
    
    if (encoded.isEmpty) return result;
    
    final addressStrings = encoded.split(';');
    for (final addressString in addressStrings) {
      if (addressString.trim().isEmpty) continue;
      
      final parts = addressString.split('|');
      if (parts.length >= 7) {
        try {
          result.add({
            'id': parts[0],
            'nickname': parts[1],
            'city': parts[2],
            'neighborhood': parts[3],
            'street': parts[4],
            'notes': parts[5],
            'isDefault': parts[6] == 'true',
            'createdAt': int.tryParse(parts[7]) ?? DateTime.now().millisecondsSinceEpoch,
          });
        } catch (e) {
          if (kDebugMode) print('Error decoding address: $e');
        }
      }
    }
    
    return result;
  }
}
