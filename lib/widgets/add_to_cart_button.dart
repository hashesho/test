import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../screens/sign_in_screen.dart';
import '../screens/cart_screen.dart';
import '../config/cart_config.dart';

class AddToCartButton extends StatelessWidget {
  final int itemCount;
  final double totalPrice;
  final VoidCallback? onTap;
  final bool isLoggedIn;
  final VoidCallback? onLogin;

  const AddToCartButton({
    super.key,
    required this.itemCount,
    required this.totalPrice,
    this.onTap,
    this.isLoggedIn = false,
    this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: CartConfig.cartButtonMargin,
      height: CartConfig.cartButtonHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(CartConfig.cartButtonBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final isUserLoggedIn = isLoggedIn;
            
            if (isUserLoggedIn) {
              onTap?.call();
            } else {
              // Show sign in dialog
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(CartConfig.signInRequiredTitle),
                  content: const Text('You need to sign in to view your cart.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(CartConfig.cancelButtonText),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                        // Navigate to sign in screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignInScreen(
                              onSignInSuccess: () {
                                // After successful sign in, go to cart
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CartScreen(
                                      isLoggedIn: true,
                                      onLogin: onLogin,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      child: Text(CartConfig.signInButtonText),
                    ),
                  ],
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(CartConfig.cartButtonBorderRadius),
          child: Padding(
            padding: CartConfig.cartButtonPadding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          itemCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'View Cart',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '\$${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}