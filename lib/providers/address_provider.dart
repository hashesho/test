import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_address.dart';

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

  Future<void> loadAddresses() async {
    try {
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

  Future<void> _saveAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save addresses
      final addressesJson = _addresses.map((address) => address.toJson()).toList();
      final addressesString = _encodeAddresses(addressesJson);
      await prefs.setString(_addressesKey, addressesString);
      
      // Save default address ID
      if (_defaultAddressId != null) {
        await prefs.setString(_defaultAddressKey, _defaultAddressId!);
      }
    } catch (e) {
      if (kDebugMode) print('Error saving addresses: $e');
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
    
    final addressEntries = encoded.split(';');
    for (final entry in addressEntries) {
      final parts = entry.split('|');
      if (parts.length >= 8) {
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
      }
    }
    
    return result;
  }

  // Helper method to generate unique ID
  String generateUniqueId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + _addresses.length.toString();
  }

  // Clear addresses when user logs out
  Future<void> onUserSignOut() async {
    try {
      // Clear all addresses from memory
      _addresses.clear();
      _defaultAddressId = null;
      
      // Clear from storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_addressesKey);
      await prefs.remove(_defaultAddressKey);
      
      notifyListeners();
      
      if (kDebugMode) {
        print('✅ Cleared all addresses on logout');
      }
    } catch (e) {
      if (kDebugMode) print('Error clearing addresses on logout: $e');
    }
  }

  // Clear user addresses for state synchronization
  void clearUserAddresses() {
    _addresses.clear();
    _defaultAddressId = null;
    notifyListeners();
    
    if (kDebugMode) {
      print('✅ Cleared user addresses for state sync');
    }
  }

  // Get address count
  int get addressCount => _addresses.length;

  // Check if user has any addresses
  bool get hasAddresses => _addresses.isNotEmpty;
}
