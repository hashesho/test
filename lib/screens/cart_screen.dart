import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../widgets/cart_item_card.dart';
import '../l10n/app_localizations.dart';
import 'checkout_screen.dart';
import '../config/cart_config.dart';
import '../main.dart';
import 'sign_in_screen.dart';

class CartScreen extends StatefulWidget {
  final bool isLoggedIn;
  final VoidCallback? onLogin;

  const CartScreen({super.key, this.isLoggedIn = false, this.onLogin});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<CartItem> cartItems = [
    CartItem(
      id: '1',
      foodItem: FoodItem(
        id: '1',
        name: 'Margherita Pizza',
        description: 'Fresh tomatoes, mozzarella, basil',
        imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
        price: 12.99,
        category: 'Pizza',
        ingredients: ['Tomatoes', 'Mozzarella', 'Basil', 'Olive Oil'],
        allergens: ['Dairy', 'Gluten'],
        isAvailable: true,
        isVegetarian: true,
        isVegan: false,
        preparationTime: 20,
        rating: 4.8,
        reviewCount: 156,
        variations: [],
      ),
      quantity: 2,
      selectedOptions: [],
      specialInstructions: 'Extra cheese',
      totalPrice: 25.98,
    ),
    CartItem(
      id: '2',
      foodItem: FoodItem(
        id: '3',
        name: 'Caesar Salad',
        description: 'Romaine lettuce, parmesan, croutons',
        imageUrl: 'https://images.unsplash.com/photo-1550304963-5e7f4b8c5c0e?w=400',
        price: 8.99,
        category: 'Salads',
        ingredients: ['Romaine Lettuce', 'Parmesan', 'Croutons', 'Caesar Dressing'],
        allergens: ['Dairy', 'Eggs', 'Fish'],
        isAvailable: true,
        isVegetarian: true,
        isVegan: false,
        preparationTime: 10,
        rating: 4.5,
        reviewCount: 89,
        variations: [],
      ),
      quantity: 1,
      selectedOptions: [],
      specialInstructions: '',
      totalPrice: 8.99,
    ),
  ];

  double get subtotal {
    return cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get deliveryFee => CartConfig.defaultDeliveryFee;
  double get tax => subtotal * CartConfig.defaultTaxRate;
  double get total => subtotal + deliveryFee + tax;

  void updateQuantity(String itemId, int newQuantity) {
    setState(() {
      final index = cartItems.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        if (newQuantity <= 0) {
          cartItems.removeAt(index);
        } else {
          cartItems[index] = cartItems[index].copyWith(
            quantity: newQuantity,
            totalPrice: cartItems[index].foodItem.price * newQuantity,
          );
        }
      }
    });
  }

  void removeItem(String itemId) {
    setState(() {
      cartItems.removeWhere((item) => item.id == itemId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoggedIn = widget.isLoggedIn;
  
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
                        widget.onLogin?.call();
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
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final cartItem = cartItems[index];
              return CartItemCard(
                cartItem: cartItem,
                onQuantityChanged: (newQuantity) {
                  updateQuantity(cartItem.id, newQuantity);
                },
                onRemove: () {
                  removeItem(cartItem.id);
                },
              );
            },
          ),
        ),
        _buildOrderSummary(l10n),
      ],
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
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CheckoutScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.checkout,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
