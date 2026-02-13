import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/cart_provider.dart';
import '../providers/address_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../models/cart_item.dart';
import '../models/user_address.dart';
import '../models/order.dart';
import '../models/restaurant.dart';
import '../l10n/app_localizations.dart';
import 'add_address_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _instructionsController = TextEditingController();
  String? _selectedAddressId;
  bool _isLoadingAddresses = true;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final addressProvider = Provider.of<AddressProvider>(context, listen: false);
    await addressProvider.loadAddresses();
    
    // Select default address if available
    if (addressProvider.defaultAddress != null) {
      setState(() {
        _selectedAddressId = addressProvider.defaultAddress!.id;
        _isLoadingAddresses = false;
      });
    } else {
      setState(() {
        _isLoadingAddresses = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.checkout),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDeliveryAddress(l10n),
            const SizedBox(height: 24),
            _buildOrderItemsSummary(l10n),
            const SizedBox(height: 24),
            // _buildPaymentMethod(l10n), // Temporarily disabled
            const SizedBox(height: 24),
            _buildOrderInstructions(l10n),
            const SizedBox(height: 24),
            _buildOrderSummary(l10n),
            const SizedBox(height: 24),
            _buildPlaceOrderButton(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryAddress(AppLocalizations l10n) {
    return Consumer<AddressProvider>(
      builder: (context, addressProvider, child) {
        if (_isLoadingAddresses) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final addresses = addressProvider.addresses;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.deliveryAddress,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (addresses.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No addresses found',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first delivery address',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...addresses.map((address) => _buildAddressCard(address)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddAddressScreen(),
                  ),
                );
                if (result == true) {
                  _loadAddresses(); // Reload addresses after adding new one
                }
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.addNewAddress),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAddressCard(UserAddress address) {
    final isSelected = _selectedAddressId == address.id;
    final isDefault = address.isDefault;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: isSelected
            ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
            : Colors.white,
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedAddressId = address.id;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[400],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          address.nickname,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.black,
                          ),
                        ),
                        if (isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Default',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.fullAddress,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderItemsSummary(AppLocalizations l10n) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final items = cartProvider.items;
        
        if (items.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 12),
                Text(
                  'Your cart is empty',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  // Table header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Item',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'Qty',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Price',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Table items
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _buildOrderItemRow(item);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderItemRow(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Item name
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.foodItem.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                if (item.selectedOptions.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.selectedOptions.entries
                        .map((entry) => '${entry.key}: ${entry.value}')
                        .join(', '),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Quantity
          Expanded(
            flex: 1,
            child: Text(
              'x${item.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          // Price
          Expanded(
            flex: 2,
            child: Text(
              '${item.totalPrice.toStringAsFixed(0)} SYP',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInstructions(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.orderInstructions,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _instructionsController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l10n.addSpecialInstructions,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(AppLocalizations l10n) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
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
              _buildSummaryRow(l10n.subtotal, '${cartProvider.subtotal.toStringAsFixed(0)} SYP'),
              _buildSummaryRow(l10n.deliveryFee, '${cartProvider.deliveryFee.toStringAsFixed(0)} SYP'),
              const Divider(),
              _buildSummaryRow(
                l10n.total,
                '${(cartProvider.subtotal + cartProvider.deliveryFee).toStringAsFixed(0)} SYP',
                isBold: true,
              ),
            ],
          ),
        );
      },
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

  Widget _buildPlaceOrderButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isPlacingOrder ? null : _sendOrderViaWhatsApp,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isPlacingOrder
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Placing Order...'),
                ],
              )
            : Text(l10n.placeOrder),
      ),
    );
  }

  Future<void> _sendOrderViaWhatsApp() async {
    setState(() {
      _isPlacingOrder = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final addressProvider = Provider.of<AddressProvider>(context, listen: false);
    
    // Check if cart has items
    if (cartProvider.items.isEmpty) {
      setState(() {
        _isPlacingOrder = false;
      });
      _showErrorDialog('Your cart is empty. Please add items before placing an order.');
      return;
    }
    
    // Check if address is selected
    if (_selectedAddressId == null) {
      setState(() {
        _isPlacingOrder = false;
      });
      _showErrorDialog('Please select a delivery address before placing an order.');
      return;
    }
    
    final selectedAddress = addressProvider.getAddressById(_selectedAddressId!)!;
    
    try {
      // Get restaurant phone from current restaurant in cart
      String restaurantPhone = '+9631122334477'; // Default phone
      
      // Try to get phone from cart provider's current restaurant
      if (cartProvider.currentRestaurantId != null) {
        // In a real implementation, this would come from the restaurant model
        // For now, we'll use the hardcoded values but this is where you'd
        // fetch the restaurant and get its phone property
        switch (cartProvider.currentRestaurantId) {
          case '1':
            restaurantPhone = '+9631122334466'; // Pizza Palace
            break;
          case '2':
            restaurantPhone = '+9631122334466'; // Burger House
            break;
          case '3':
            restaurantPhone = '+9631122334477'; // Sushi Master
            break;
          case '4':
            restaurantPhone = '+9631122334488'; // Wok Dragon
            break;
          case '5':
            restaurantPhone = '+9631122334499'; // Taco Fiesta
            break;
          default:
            restaurantPhone = '+9631122334477'; // Default fallback
        }
      }
      
      // Validate phone number
      if (restaurantPhone.isEmpty || !restaurantPhone.startsWith('+')) {
        setState(() {
          _isPlacingOrder = false;
        });
        _showErrorDialog('Invalid restaurant phone number. Please contact support.');
        return;
      }
      
      // Build WhatsApp message
      final message = _buildWhatsAppMessage(cartProvider, selectedAddress);
      
      // Validate message
      if (message.isEmpty) {
        setState(() {
          _isPlacingOrder = false;
        });
        _showErrorDialog('Failed to generate order message. Please try again.');
        return;
      }
      
      // Encode message for URL
      final encodedMessage = Uri.encodeComponent(message);
      
      // Create WhatsApp URL
      final whatsappUrl = 'https://wa.me/$restaurantPhone?text=$encodedMessage';
      
      // Validate URL
      final uri = Uri.parse(whatsappUrl);
      if (!uri.hasScheme || !uri.hasAuthority) {
        setState(() {
          _isPlacingOrder = false;
        });
        _showErrorDialog('Invalid WhatsApp URL. Please try again.');
        return;
      }
      
      // Launch WhatsApp
      final canLaunch = await canLaunchUrl(uri);
      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        
        // Save order to local storage
        await _saveOrderToHistory(cartProvider, selectedAddress);
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order sent successfully via WhatsApp!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          
          // Clear cart after successful order
          cartProvider.clearCart();
          
          // Navigate back to home
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      } else {
        setState(() {
          _isPlacingOrder = false;
        });
        _showErrorDialog('Could not launch WhatsApp. Please make sure WhatsApp is installed on your device.');
      }
    } catch (e) {
      setState(() {
        _isPlacingOrder = false;
      });
      _showErrorDialog('An error occurred while sending your order: ${e.toString()}');
    }
  }

  String _buildWhatsAppMessage(CartProvider cartProvider, UserAddress address) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final buffer = StringBuffer();
    
    // Order header with localization
    if (isArabic) {
      buffer.writeln('🍔 *طلب جديد* 🍔');
      buffer.writeln('');
      buffer.writeln('*المطعم:* ${cartProvider.currentRestaurantName ?? "المطعم"}');
      buffer.writeln('');
      
      // Customer info
      buffer.writeln('👤 *معلومات العميل*');
      buffer.writeln('*الاسم:* [اسم العميل]'); // You can get this from user profile
      buffer.writeln('*العنوان:* ${address.fullAddress}');
      buffer.writeln('');
      
      // Order items
      buffer.writeln('📋 *تفاصيل الطلب*');
      buffer.writeln('');
      
      for (int i = 0; i < cartProvider.items.length; i++) {
        final item = cartProvider.items[i];
        buffer.writeln('*${i + 1}. ${item.foodItem.name}*');
        buffer.writeln('   الكمية: ${item.quantity}');
        buffer.writeln('   السعر: ${item.totalPrice.toStringAsFixed(0)} ل.س');
        
        if (item.selectedOptions.isNotEmpty) {
          final options = item.selectedOptions.values.map((opt) => opt.toString()).join(', ');
          buffer.writeln('   الإضافات: $options');
        }
        
        if (item.specialInstructions.isNotEmpty) {
          buffer.writeln('   ملاحظات: ${item.specialInstructions}');
        }
        buffer.writeln('');
      }
      
      // Order summary
      buffer.writeln('💰 *ملخص الطلب*');
      buffer.writeln('المجموع الفرعي: ${cartProvider.subtotal.toStringAsFixed(0)} ل.س');
      buffer.writeln('رسوم التوصيل: ${cartProvider.deliveryFee.toStringAsFixed(0)} ل.س');
      buffer.writeln('*الإجمالي: ${cartProvider.total.toStringAsFixed(0)} ل.س*');
      buffer.writeln('');
      
      // Delivery instructions
      if (_instructionsController.text.isNotEmpty) {
        buffer.writeln('📝 *تعليمات التوصيل*');
        buffer.writeln(_instructionsController.text);
        buffer.writeln('');
      }
      
      // Footer
      buffer.writeln('🚚 *معلومات التوصيل*');
      buffer.writeln('وقت الطلب: ${DateTime.now().toString().substring(0, 16)}');
      buffer.writeln('');
      buffer.writeln('شكرا لك! 🙏');
      
    } else {
      buffer.writeln('🍔 *NEW ORDER* 🍔');
      buffer.writeln('');
      buffer.writeln('*Restaurant:* ${cartProvider.currentRestaurantName ?? "Restaurant"}');
      buffer.writeln('');
      
      // Customer info
      buffer.writeln('👤 *CUSTOMER INFORMATION*');
      buffer.writeln('*Name:* [Customer Name]'); // You can get this from user profile
      buffer.writeln('*Address:* ${address.fullAddress}');
      buffer.writeln('');
      
      // Order items
      buffer.writeln('📋 *ORDER DETAILS*');
      buffer.writeln('');
      
      for (int i = 0; i < cartProvider.items.length; i++) {
        final item = cartProvider.items[i];
        buffer.writeln('*${i + 1}. ${item.foodItem.name}*');
        buffer.writeln('   Quantity: ${item.quantity}');
        buffer.writeln('   Price: ${item.totalPrice.toStringAsFixed(0)} SYP');
        
        if (item.selectedOptions.isNotEmpty) {
          final options = item.selectedOptions.entries.map((entry) => '${entry.key}: ${entry.value}').join(', ');
          buffer.writeln('   Options: $options');
        }
        
        if (item.specialInstructions.isNotEmpty) {
          buffer.writeln('   Notes: ${item.specialInstructions}');
        }
        buffer.writeln('');
      }
      
      // Order summary
      buffer.writeln('💰 *ORDER SUMMARY*');
      buffer.writeln('Subtotal: ${cartProvider.subtotal.toStringAsFixed(0)} SYP');
      buffer.writeln('Delivery Fee: ${cartProvider.deliveryFee.toStringAsFixed(0)} SYP');
      buffer.writeln('*Total: ${cartProvider.total.toStringAsFixed(0)} SYP*');
      buffer.writeln('');
      
      // Delivery instructions
      if (_instructionsController.text.isNotEmpty) {
        buffer.writeln('📝 *DELIVERY INSTRUCTIONS*');
        buffer.writeln(_instructionsController.text);
        buffer.writeln('');
      }
      
      // Footer
      buffer.writeln('🚚 *DELIVERY INFORMATION*');
      buffer.writeln('Order placed at: ${DateTime.now().toString().substring(0, 16)}');
      buffer.writeln('');
      buffer.writeln('Thank you! 🙏');
    }
    
    return buffer.toString();
  }

  Future<void> _saveOrderToHistory(CartProvider cartProvider, UserAddress address) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      
      // Create a mock restaurant for the order (in real app, get from cart provider)
      final restaurant = Restaurant(
        id: cartProvider.currentRestaurantId ?? '1',
        name: cartProvider.currentRestaurantName ?? 'Restaurant',
        description: 'Restaurant description',
        imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
        coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
        rating: 4.5,
        deliveryTime: 30,
        deliveryFee: cartProvider.deliveryFee,
        cuisine: 'Various',
        address: 'Restaurant Address',
        isOpen: true,
        categories: ['Food'],
        facebookUrl: '',
        instagramUrl: '',
        phone: '+9631122334477',
        latitude: 36.5046,
        longitude: 40.7465,
      );
      
      // Create the order
      final order = Order(
        id: 'ORDER_${DateTime.now().millisecondsSinceEpoch}',
        userId: authProvider.user ?? 'guest',
        restaurant: restaurant,
        items: List.from(cartProvider.items),
        subtotal: cartProvider.subtotal,
        deliveryFee: cartProvider.deliveryFee,
        total: cartProvider.total,
        deliveryAddress: address.fullAddress,
        status: OrderStatus.pending,
        orderDate: DateTime.now(),
        estimatedDeliveryTime: DateTime.now().add(Duration(minutes: restaurant.deliveryTime)),
        paymentMethod: 'Cash on Delivery',
        specialInstructions: _instructionsController.text,
      );
      
      // Save the order
      await orderProvider.saveOrder(order);
      
    } catch (e) {
      // Log error but don't show to user as WhatsApp order was successful
      print('Error saving order to history: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
