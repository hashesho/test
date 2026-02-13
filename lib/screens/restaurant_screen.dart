import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:shimmer/shimmer.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../models/cart_item.dart';
import '../models/category_model.dart';
import '../widgets/food_item_card.dart';
import '../widgets/add_to_cart_button.dart';
import '../widgets/simple_rating_button.dart';
import '../widgets/loading_states.dart';
import '../widgets/category_tab.dart';
import '../providers/locale_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/rating_provider.dart';
import '../providers/menu_provider.dart';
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
  final ScrollController _scrollController = ScrollController();
  
  // Location and distance variables
  Position? _userPosition;
  double _distance = 0.0;
  bool _isLoadingDistance = false;
  String _graphhopperApiKey = '58778fe3-309f-4182-b039-d7d7ac1e9a11';
  
  final String restaurantPhone = '+1 (234) 567-8900';
  final String restaurantAddress = '123 Food Street, Al-Hasakah, Syria';
  final double restaurantLatitude = 36.5046; // Al-Hasakah, Syria coordinates
  final double restaurantLongitude = 40.7465;
  final List<String> categories = [
    'All', 'Pizza', 'Burger', 'Sushi', 'Chinese', 'Italian', 'Mexican', 'Indian', 'Thai'
  ];

  final List<String> categoriesAr = [
    'الكل', 'بيتزا', 'برجر', 'سوشي', 'صيني', 'إيطالي', 'مكسيكي', 'هندي', 'تايلاندي'
  ];

  List<String> get categoriesList {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    return localeProvider.isArabic() ? categoriesAr : categories;
  }

  @override
  void initState() {
    super.initState();
    
    // Setup scroll listener for infinite scrolling
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      
      if (_scrollController.position.pixels >= 
          _scrollController.position.maxScrollExtent - 200) {
        _loadMoreMenuItems();
      }
    });
    
    // Initialize RatingProvider and load menu items
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RatingProvider>(context, listen: false).loadRatings();
      Provider.of<MenuProvider>(context, listen: false)
          .loadMenuItems(widget.restaurant.id);
    });
    
    // Get user location and calculate distance
    _getUserLocationAndCalculateDistance();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreMenuItems() async {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    if (!menuProvider.hasReachedEnd && !menuProvider.isLoading) {
      await menuProvider.loadMoreItems();
    }
  }

  Future<void> _onCategorySelected(String category) async {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    await menuProvider.filterByCategory(category);
  }

  List<CategoryModel> _getEnhancedCategories(MenuProvider menuProvider) {
    // Always use all menu items for category creation, not filtered items
    final allMenuItems = menuProvider.allMenuItems.isNotEmpty 
        ? menuProvider.allMenuItems 
        : menuProvider.menuItems;
    
    final baseCategories = menuProvider.getCategoriesWithIcons(context);
    
    // Add special categories (they will be sorted properly in CategoryModel)
    final enhancedCategories = <CategoryModel>[];
    
    // Add "Popular" category - use ALL items, not filtered items
    final popularItems = allMenuItems.where((item) => item.rating > 4.0).toList();
    if (popularItems.isNotEmpty) {
      enhancedCategories.add(CategoryModel(
        id: 'popular',
        name: 'Popular',
        icon: 'trending_up',
        itemCount: popularItems.length,
        isPopular: true,
        isSpecial: true,
      ));
    }
    
    // Add "Nearby" category (based on user location if available)
    if (_userPosition != null) {
      final nearbyItems = allMenuItems.where((item) {
        // Simple distance check - in real app, use proper distance calculation
        return item.isAvailable; // Placeholder for nearby logic
      }).toList();
      
      if (nearbyItems.isNotEmpty) {
        enhancedCategories.add(CategoryModel(
          id: 'nearby',
          name: 'Nearby',
          icon: 'location_on',
          itemCount: nearbyItems.length,
          isPopular: false,
          isSpecial: true,
        ));
      }
    }
    
    // Add regular categories (already sorted)
    enhancedCategories.addAll(baseCategories);
    
    // Apply final sorting to ensure proper order
    return CategoryModel.sortCategories(enhancedCategories);
  }

  // Location methods
  Future<void> _getUserLocationAndCalculateDistance() async {
    setState(() {
      _isLoadingDistance = true;
    });

    try {
      // Get user's current location
      Position position = await _getCurrentLocation();
      setState(() {
        _userPosition = position;
      });
      
      // Calculate distance to restaurant
      await _calculateDistance();
    } catch (e) {
      print('Error getting location: $e');
      setState(() {
        _isLoadingDistance = false;
      });
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are disabled
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> _calculateDistance() async {
    if (_userPosition == null || widget.restaurant.latitude == null || widget.restaurant.longitude == null) return;

    try {
      final String url = 'https://graphhopper.com/api/1/route'
          '?point=${_userPosition!.latitude},${_userPosition!.longitude}'
          '&point=${widget.restaurant.latitude},${widget.restaurant.longitude}'
          '&vehicle=car'
          '&key=$_graphhopperApiKey'
          '&points_encoded=false';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['paths'] != null && data['paths'].isNotEmpty) {
          final distanceInMeters = data['paths'][0]['distance'];
          setState(() {
            _distance = distanceInMeters / 1000; // Convert to kilometers
            _isLoadingDistance = false;
          });
        }
      } else {
        print('GraphHopper API Error: ${response.statusCode}');
        setState(() {
          _isLoadingDistance = false;
        });
      }
    } catch (e) {
      print('Error calculating distance: $e');
      setState(() {
        _isLoadingDistance = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = context.watch<LocaleProvider>().isArabic();
    if (!categoriesList.contains(Provider.of<MenuProvider>(context, listen: false).selectedCategory)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) { // Add safety check
          _onCategorySelected('All');
        }
      });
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
            child: Consumer<MenuProvider>(
              builder: (context, menuProvider, child) {
                return _buildCategoryTabs(menuProvider);
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: Consumer<MenuProvider>(
              builder: (context, menuProvider, child) {
                if (menuProvider.isLoading && menuProvider.menuItems.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _buildMenuLoadingState(),
                  );
                }

                if (menuProvider.error != null) {
                  return SliverToBoxAdapter(
                    child: _buildMenuErrorState(menuProvider.error!),
                  );
                }

                if (menuProvider.menuItems.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _buildMenuEmptyState(),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == menuProvider.menuItems.length) {
                        return _buildLoadingIndicator();
                      }

                      final foodItem = menuProvider.menuItems[index];
                      
                      return Consumer<CartProvider>(
                        builder: (context, cart, child) {
                          final existingCartItem = cart.items.where((item) => item.foodItem.id == foodItem.id).firstOrNull;
                          
                          return FoodItemCard(
                            cartItem: existingCartItem ?? CartItem(
                              id: foodItem.id,
                              foodItem: foodItem,
                              quantity: 1,
                              selectedOptions: <String, dynamic>{},
                              specialInstructions: '',
                              totalPrice: foodItem.price,
                            ),
                            onTap: () {
                              // Show food item details
                            },
                            onQuantityChanged: (newQuantity) {
                              if (newQuantity <= 0) return; // Prevent zero or negative quantity
                              
                              // Re-check cart for latest state
                              final currentCart = Provider.of<CartProvider>(context, listen: false);
                              final currentCartItem = currentCart.items.where((item) => item.foodItem.id == foodItem.id).firstOrNull;
                              
                              if (currentCartItem != null) {
                                // Update existing item quantity
                                cart.updateQuantity(currentCartItem.id, newQuantity);
                              } else {
                                // Add new item with selected quantity
                                cart.addItem(
                                  foodItem,
                                  widget.restaurant.id,
                                  widget.restaurant.name,
                                  quantity: newQuantity,
                                  selectedOptions: <String, dynamic>{},
                                  specialInstructions: '',
                                );
                              }
                            },
                            onAddToCart: () {
                              // Handle simple add button click (for backward compatibility)
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              final isLoggedIn = authProvider.isLoggedIn;
                              
                              if (isLoggedIn) {
                                try {
                                  cart.addItem(
                                    foodItem,
                                    widget.restaurant.id,
                                    widget.restaurant.name,
                                    quantity: 1,
                                    selectedOptions: <String, dynamic>{},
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
                      );
                    },
                    childCount: menuProvider.menuItems.length + (menuProvider.hasReachedEnd ? 0 : 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.hasItems) {
            return Container(
              height: 60,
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              if (cart.itemCount > 0)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Text(
                                      '${cart.itemCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'View Cart',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${cart.total.toStringAsFixed(0)} SYP',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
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
        SimpleRatingButton(
          restaurantId: widget.restaurant.id,
          restaurantName: widget.restaurant.name,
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
          Consumer<RatingProvider>(
            builder: (context, ratingProvider, child) {
              final avgRating = ratingProvider.getRestaurantRating(widget.restaurant.id);
              final ratingCount = ratingProvider.getRatingCount(widget.restaurant.id);
              final displayRating = avgRating > 0 ? avgRating : widget.restaurant.rating;
              final displayCount = ratingCount > 0 ? ratingCount : 100;
              
              return Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    displayRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '($displayCount ratings)',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
             /*   _buildInfoItem(
                  Icons.access_time,
                  '${widget.restaurant.deliveryTime} min',
                  'Delivery Time',
                ),
                const SizedBox(width: 24),
                _buildInfoItem(
                  Icons.delivery_dining,
                  '\$${widget.restaurant.deliveryFee.toStringAsFixed(2)}',
                  'Delivery Fee',
                ),*/
                const SizedBox(width: 24),
                _buildInfoItem(
                  Icons.location_on,
                  _isLoadingDistance 
                      ? l10n.loading 
                      : '${_distance.toStringAsFixed(1)} km',
                  l10n.distance,
                ),
                const SizedBox(width: 24),
                // Social Media Icons
                if (widget.restaurant.facebookUrl != null)
                  _buildSocialMediaIcon(
                    Icons.facebook,
                    l10n.facebook,
                    widget.restaurant.facebookUrl!,
                    const Color(0xFF1877F2),
                  ),
                if (widget.restaurant.facebookUrl != null && widget.restaurant.instagramUrl != null)
                  const SizedBox(width: 12),
                if (widget.restaurant.instagramUrl != null)
                  _buildSocialMediaIcon(
                    FontAwesomeIcons.instagram,
                    l10n.instagram,
                    widget.restaurant.instagramUrl!,
                    const Color(0xFFE4405F),
                  ),
              ],
            ),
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

  Widget _buildCategoryTabs(MenuProvider menuProvider) {
    final categories = _getEnhancedCategories(menuProvider);
    
    return AnimatedCategoryList(
      categories: categories,
      selectedCategory: menuProvider.selectedCategory,
      onCategorySelected: _onCategorySelected,
      showItemCount: true,
      scrollController: _scrollController,
    );
  }
  Widget _buildLoadingIndicator() {
    return LoadingStates.buildSmallLoadingIndicator();
  }

  Widget _buildMenuLoadingState() {
    return LoadingStates.buildShimmerList(itemCount: 3);
  }

  Widget _buildMenuItemShimmer() {
    return LoadingStates.buildShimmer(height: 120);
  }

  Widget _buildMenuErrorState(String error) {
    return LoadingStates.buildError(
      error: error,
      onRetry: () {
        final menuProvider = Provider.of<MenuProvider>(context, listen: false);
        menuProvider.refresh();
      },
    );
  }

  Widget _buildMenuEmptyState() {
    return LoadingStates.buildEmpty(
      message: 'No menu items found',
      subtitle: 'Try selecting a different category',
      icon: Icons.restaurant_menu,
    );
  }

  Widget _buildContactAndLocationSection() {
    final l10n = AppLocalizations.of(context)!;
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
                  label: Text(l10n.call),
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
                        'Mon-Sun: 9:00 AM - 11:00 PM',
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

  Widget _buildSocialMediaIcon(
    IconData icon,
    String platform,
    String url,
    Color color,
  ) {
    return InkWell(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not launch $platform'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          color: color,
          size: 24,
        ),
      ),
    );
  }

}
