import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/cart_item.dart';
import '../widgets/food_item_card.dart';
import '../widgets/add_to_cart_button.dart';
import '../providers/locale_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';
import 'cart_screen.dart';
import 'sign_in_screen.dart';
import '../main.dart';
import '../config/cart_config.dart';

class RestaurantScreen extends StatefulWidget {
  final Restaurant restaurant;

  const RestaurantScreen({
    super.key,
    required this.restaurant,
  });

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedCategory = 'All';
  final String restaurantPhone = '+1 (234) 567-8900';
  final String restaurantAddress = '123 Food Street, New York, NY 10001';
  final double restaurantLatitude = 40.7128; // NYC coordinates
  final double restaurantLongitude = -74.0060;
  final String restaurantOpeningHours = 'Mon-Sun: 9:00 AM - 11:00 PM';
  final List<FoodItem> foodItems = [
    FoodItem(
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
    FoodItem(
      id: '2',
      name: 'Pepperoni Pizza',
      description: 'Pepperoni, mozzarella, tomato sauce',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      price: 14.99,
      category: 'Pizza',
      ingredients: ['Pepperoni', 'Mozzarella', 'Tomato Sauce', 'Dough'],
      allergens: ['Dairy', 'Gluten'],
      isAvailable: true,
      isVegetarian: false,
      isVegan: false,
      preparationTime: 20,
      rating: 4.7,
      reviewCount: 203,
      variations: [],
    ),
    FoodItem(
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
    FoodItem(
      id: '4',
      name: 'Classic Burger',
      description: 'Beef patty, lettuce, tomato, onion',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      price: 10.99,
      category: 'Burgers',
      ingredients: ['Beef Patty', 'Lettuce', 'Tomato', 'Onion', 'Burger Bun'],
      allergens: ['Gluten', 'Eggs'],
      isAvailable: true,
      isVegetarian: false,
      isVegan: false,
      preparationTime: 15,
      rating: 4.6,
      reviewCount: 142,
      variations: [],
    ),
  ];

  final List<FoodItem> foodItemsAr = [
    FoodItem(
      id: '1',
      name: 'بيتزا مارجريتا',
      description: 'طماطم طازجة، موزاريلا، ريحان',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      price: 12.99,
      category: 'بيتزا',
      ingredients: ['طماطم', 'موزاريلا', 'ريحان', 'زيت زيتون'],
      allergens: ['ألبان', 'جلوتين'],
      isAvailable: true,
      isVegetarian: true,
      isVegan: false,
      preparationTime: 20,
      rating: 4.8,
      reviewCount: 156,
      variations: [],
    ),
    FoodItem(
      id: '2',
      name: 'بيتزا بيبروني',
      description: 'بيبروني، موزاريلا، صلصة طماطم',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      price: 14.99,
      category: 'بيتزا',
      ingredients: ['بيبروني', 'موزاريلا', 'صلصة طماطم', 'عجين'],
      allergens: ['ألبان', 'جلوتين'],
      isAvailable: true,
      isVegetarian: false,
      isVegan: false,
      preparationTime: 20,
      rating: 4.7,
      reviewCount: 203,
      variations: [],
    ),
    FoodItem(
      id: '3',
      name: 'سلطة سيزر',
      description: 'خس روماني، بارميزان، كروتون',
      imageUrl: 'https://images.unsplash.com/photo-1550304963-5e7f4b8c5c0e?w=400',
      price: 8.99,
      category: 'سلطات',
      ingredients: ['خس روماني', 'بارميزان', 'كروتون', 'صلصة سيزر'],
      allergens: ['ألبان', 'بيض', 'سمك'],
      isAvailable: true,
      isVegetarian: true,
      isVegan: false,
      preparationTime: 10,
      rating: 4.5,
      reviewCount: 89,
      variations: [],
    ),
    FoodItem(
      id: '4',
      name: 'برجر كلاسيك',
      description: 'لحم بقري، خس، طماطم، بصل',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      price: 10.99,
      category: 'برجر',
      ingredients: ['لحم بقري', 'خس', 'طماطم', 'بصل', 'خبز برجر'],
      allergens: ['جلوتين', 'بيض'],
      isAvailable: true,
      isVegetarian: false,
      isVegan: false,
      preparationTime: 15,
      rating: 4.6,
      reviewCount: 142,
      variations: [],
    ),
  ];

  List<FoodItem> get foodItemsList {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    return localeProvider.isArabic() ? foodItemsAr : foodItems;
  }

  List<String> get categories {
    final cats = ['All', ...foodItemsList.map((item) => item.category).toSet()];
    return cats;
  }

  List<FoodItem> get filteredFoodItems {
    if (selectedCategory == 'All' || selectedCategory == 'الكل') {
      return foodItemsList;
    }
    return foodItemsList.where((item) => item.category == selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = context.watch<LocaleProvider>().isArabic();
    if (!categories.contains(selectedCategory)) {
      selectedCategory = categories.first;
      _tabController = TabController(length: categories.length, vsync: this);
    }
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildRestaurantInfo(),
                const SizedBox(height: 16),
                _buildContactAndLocationSection(), // New section
                const SizedBox(height: 16),
                
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _buildCategoryTabs(),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final foodItem = filteredFoodItems[index];
                  return FoodItemCard(
                    cartItem: CartItem(
                      id: foodItem.id,
                      foodItem: foodItem,
                      quantity: 1,
                      selectedOptions: [],
                      specialInstructions: '',
                      totalPrice: foodItem.price,
                    ),
                    onTap: () {
                      // Show food item details
                    },
                    onAddToCart: () {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      final isLoggedIn = authProvider.isLoggedIn;
                      
                      if (isLoggedIn) {
                        final cart = Provider.of<CartProvider>(context, listen: false);
                        
                        // Check if we can add items from this restaurant
                        if (!cart.canAddItemFromRestaurant(widget.restaurant.id, widget.restaurant.name)) {
                          // Show error message for multiple restaurants
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Cannot add items from multiple restaurants. Your cart contains items from ${cart.currentRestaurantName}. Please clear your cart first.'),
                              duration: const Duration(seconds: 3),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        
                        try {
                          cart.addItem(
                            foodItem,
                            widget.restaurant.id,
                            widget.restaurant.name,
                            quantity: 1,
                            selectedOptions: [],
                            specialInstructions: '',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${foodItem.name} ${CartConfig.itemAddedMessage}'),
                              duration: CartConfig.snackBarDuration,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              duration: const Duration(seconds: 3),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } else {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(CartConfig.signInRequiredTitle),
                            content: Text(CartConfig.signInRequiredMessage),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(CartConfig.cancelButtonText),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignInScreen(
                                        onSignInSuccess: () {
                                          Navigator.pop(context);
                                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                                          authProvider.login();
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
                  );
                },
                childCount: filteredFoodItems.length,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Builder(
        builder: (context) {
          return Consumer<CartProvider>(
            builder: (context, cart, child) {
              return AddToCartButton(
                itemCount: cart.itemCount,
                totalPrice: cart.subtotal,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            // Search functionality
          },
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.search, color: Colors.black),
          ),
        ),
        IconButton(
          onPressed: () {
            // Favorite functionality
          },
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.favorite_border, color: Colors.black),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: CachedNetworkImage(
          imageUrl: widget.restaurant.coverImage,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[300],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.restaurant, size: 50),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantInfo() {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.restaurant.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.restaurant.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.restaurant.rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${widget.restaurant.rating.toString().split('.')[1]}k+)',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: widget.restaurant.isOpen
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.restaurant.isOpen ? l10n.open : l10n.closed,
                            style: TextStyle(
                              color: widget.restaurant.isOpen
                                  ? Colors.green
                                  : Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: widget.restaurant.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.restaurant),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoItem(
                Icons.access_time,
                '${widget.restaurant.deliveryTime} min',
                'Delivery Time',
              ),
              const SizedBox(width: 24),
              _buildInfoItem(
                Icons.delivery_dining,
                '\$${widget.restaurant.deliveryFee.toStringAsFixed(2)}',
                'Delivery Fee',
              ),
              const SizedBox(width: 24),
              _buildInfoItem(
                Icons.location_on,
                '2.5 km',
                'Distance',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;
          
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  _tabController.animateTo(index);
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildContactAndLocationSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Contact Info Row
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Phone Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.phone,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Phone Number and Call Button
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Contact Number',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        restaurantPhone,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Call Button
                ElevatedButton.icon(
                  onPressed: _makePhoneCall,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                ),
              ],
            ),
          ),
          
          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(
              color: Colors.grey[300],
              height: 1,
            ),
          ),
          
          // Address Row
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Address and Directions Button
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restaurant Address',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        restaurantAddress,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        restaurantOpeningHours,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Google Maps Preview
          _buildMapPreview(),
        ],
      ),
    );
  }

  // NEW: Google Maps Preview Widget
  Widget _buildMapPreview() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: _openGoogleMaps,
      child: Container(
        height: 150,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Map Placeholder (Replace with real map later)
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Container(
                color: isDark ? Colors.grey[800] : Colors.grey[200],
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map,
                        size: 40,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Google Maps Preview',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tap to open in Maps',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Open in Maps Button
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Get Directions',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Location Pin
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '📍 Location',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NEW: Function to make phone call
  Future<void> _makePhoneCall() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: restaurantPhone,
    );
    
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      // Show error snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cannot make a call: $restaurantPhone'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // NEW: Function to open Google Maps
  Future<void> _openGoogleMaps() async {
    final String mapsUrl = 'https://www.google.com/maps/search/?api=1&query=${widget.restaurant.address}';
    final Uri mapsUri = Uri.parse(mapsUrl);
    
    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri);
    } else {
      // Show error snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot open Google Maps'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

}
