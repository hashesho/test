import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';

class StateSyncManager {
  static void syncAuthState(BuildContext context) {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      
      // Clear user-specific data when logging out
      if (!authProvider.isLoggedIn) {
        addressProvider.clearUserAddresses();
        
        // Clear any other user-specific state here
        // For example: clear cart, preferences, etc.
      }
      
      if (kDebugMode) {
        print('StateSync: Auth state synchronized - isLoggedIn: ${authProvider.isLoggedIn}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('StateSync: Error syncing auth state: $e');
      }
    }
  }
  
  static void syncAddressState(BuildContext context) {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      
      // Only allow address operations when user is logged in
      if (!authProvider.isLoggedIn) {
        addressProvider.clearUserAddresses();
      }
      
      if (kDebugMode) {
        print('StateSync: Address state synchronized - user logged in: ${authProvider.isLoggedIn}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('StateSync: Error syncing address state: $e');
      }
    }
  }
  
  static void syncCartState(BuildContext context) {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      
      // Clear cart when user logs out
      if (!authProvider.isLoggedIn) {
        cartProvider.clearCart();
      }
      
      if (kDebugMode) {
        print('StateSync: Cart state synchronized - user logged in: ${authProvider.isLoggedIn}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('StateSync: Error syncing cart state: $e');
      }
    }
  }
  
  static void syncAllStates(BuildContext context) {
    if (kDebugMode) {
      print('StateSync: Starting full state synchronization...');
    }
    
    syncAuthState(context);
    syncAddressState(context);
    syncCartState(context);
    
    if (kDebugMode) {
      print('StateSync: Full state synchronization completed');
    }
  }
  
  static void onUserLogin(BuildContext context) {
    if (kDebugMode) {
      print('StateSync: User logged in - syncing states...');
    }
    
    syncAllStates(context);
  }
  
  static void onUserLogout(BuildContext context) {
    if (kDebugMode) {
      print('StateSync: User logged out - clearing states...');
    }
    
    syncAllStates(context);
  }
}
