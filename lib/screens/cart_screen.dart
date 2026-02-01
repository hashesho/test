import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../widgets/cart_item_card.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/add_to_cart_button.dart';
import 'checkout_screen.dart';
import '../config/cart_config.dart';
import '../l10n/app_localizations.dart';
import 'sign_in_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  
  List<CartItem> get cartItems {
    return Provider.of<CartProvider>(context).items;
  }

  double get subtotal {
    return Provider.of<CartProvider>(context).subtotal;
  }

  double get deliveryFee => CartConfig.defaultDeliveryFee;

  double get tax => subtotal * CartConfig.defaultTaxRate;

  double get total => subtotal + deliveryFee + tax;

  void updateQuantity(String itemId, int newQuantity) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.updateQuantity(itemId, newQuantity);
  }

  void removeItem(String itemId) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.removeItem(itemId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
  
  if (!isLoggedIn) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cart),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 20),
            Text(
              'Please sign in to view your cart',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigate to sign in screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignInScreen(
                      onSignInSuccess: () {
                        // After successful sign in, go back to cart
                        Navigator.pop(context);
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        authProvider.login();
                      },
                    ),
                  ),
                );
              },
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cart),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: cartItems.isEmpty ? _buildEmptyCart(l10n) : _buildCartContent(l10n),
      bottomNavigationBar: cartItems.isEmpty ? null : _buildCheckoutButton(l10n),
    );
  }

  Widget _buildEmptyCart(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.yourCartIsEmpty,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addItemsFromRestaurants,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(l10n.browseRestaurants),
          ),
        ],
      ),
    );
  }

  Widget _buildCartContent(AppLocalizations l10n) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Column(
          children: [
            // Restaurant info header
            if (cart.hasItems)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.restaurant,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Order from ${cart.currentRestaurantName}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _showClearCartConfirmation(context);
                      },
                      icon: Icon(
                        Icons.clear_all,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            
            // Cart items with scrolling
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final cartItem = cart.items[index];
                  return CartItemCard(
                    cartItem: cartItem,
                    onQuantityChanged: (quantity) {
                      cart.updateQuantity(cartItem.id, quantity);
                    },
                    onRemove: () {
                      cart.removeItem(cartItem.id);
                    },
                  );
                },
              ),
            ),
            
            // Order summary
            _buildOrderSummary(l10n),
          ],
        );
      },
    );
  }

  Widget _buildOrderSummary(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.orderSummary,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(l10n.subtotal, '\$${subtotal.toStringAsFixed(2)}'),
          _buildSummaryRow(l10n.deliveryFee, '\$${deliveryFee.toStringAsFixed(2)}'),
          _buildSummaryRow(l10n.tax, '\$${tax.toStringAsFixed(2)}'),
          const Divider(),
          _buildSummaryRow(
            l10n.total,
            '\$${total.toStringAsFixed(2)}',
            isBold: true,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${l10n.estimatedDelivery}: 30-45 min',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.black : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.black : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(AppLocalizations l10n) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return AddToCartButton(
          itemCount: cart.itemCount,
          totalPrice: cart.total,
          buttonText: 'Order',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CheckoutScreen()),
            );
          },
        );
      },
    );
  }

  void _showClearCartConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to clear your cart? This will remove all items.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final cart = Provider.of<CartProvider>(context, listen: false);
              cart.clearCart();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cart cleared successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
