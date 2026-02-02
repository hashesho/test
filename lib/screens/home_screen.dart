import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/search_bar.dart';
import '../widgets/promotion_banner.dart';
import '../widgets/language_switcher.dart';
import '../providers/locale_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/rating_provider.dart';
import '../providers/address_provider.dart';
import '../l10n/app_localizations.dart';
import 'restaurant_screen.dart';
import 'cart_screen.dart';
import 'add_address_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';
  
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
    
    // Initialize providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RatingProvider>(context, listen: false).loadRatings();
      Provider.of<AddressProvider>(context, listen: false).loadAddresses();
    });
  }

  final List<Restaurant> restaurants = [
    Restaurant(
      id: '1',
      name: 'Pizza Palace',
      description: 'Authentic Italian pizza with fresh ingredients',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.8,
      deliveryTime: 30,
      deliveryFee: 2.99,
      cuisine: 'Italian',
      address: '123 Main St, Al-Hasakah',
      isOpen: true,
      categories: ['Pizza', 'Italian'],
      facebookUrl: 'https://facebook.com/pizzapalace',
      instagramUrl: 'https://instagram.com/pizzapalace',
      phone: '+9631122334455',
      latitude: 36.5046, // Al-Hasakah, Syria
      longitude: 40.7465,
    ),
    Restaurant(
      id: '2',
      name: 'Burger House',
      description: 'Gourmet burgers and fries',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      coverImage: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
      rating: 4.6,
      deliveryTime: 25,
      deliveryFee: 1.99,
      cuisine: 'American',
      address: '456 Oak Ave, Al-Hasakah',
      isOpen: true,
      categories: ['Burger', 'American'],
      facebookUrl: 'https://facebook.com/burgerhouse',
      instagramUrl: 'https://instagram.com/burgerhouse',
      phone: '+9631122334466',
      latitude: 36.5123, // Different area in Al-Hasakah
      longitude: 40.7542,
    ),
    Restaurant(
      id: '3',
      name: 'Sushi Master',
      description: 'Fresh Japanese sushi and rolls',
      imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
      coverImage: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
      rating: 4.9,
      deliveryTime: 40,
      deliveryFee: 3.99,
      cuisine: 'Japanese',
      address: '789 Pine Rd, Al-Hasakah',
      isOpen: true,
      categories: ['Sushi', 'Japanese'],
      facebookUrl: 'https://facebook.com/sushimaster',
      instagramUrl: 'https://instagram.com/sushimaster',
      phone: '+9631122334477',
      latitude: 36.4987, // Another area in Al-Hasakah
      longitude: 40.7389,
    ),
    Restaurant(
      id: '4',
      name: 'Dragon Wok',
      description: 'Traditional Chinese cuisine',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.5,
      deliveryTime: 35,
      deliveryFee: 2.49,
      cuisine: 'Chinese',
      address: '321 Elm St, Al-Hasakah',
      isOpen: false,
      categories: ['Chinese'],
      facebookUrl: 'https://facebook.com/dragonwok',
      instagramUrl: 'https://instagram.com/dragonwok',
      phone: '+9631122334488',
      latitude: 36.5201, // Another location in Al-Hasakah
      longitude: 40.7623,
    ),
  ];

  final List<Restaurant> restaurantsAr = [
    Restaurant(
      id: '1',
      name: 'قصر البيتزا',
      description: 'بيتزا إيطالية أصلية بمكونات طازجة',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.8,
      deliveryTime: 30,
      deliveryFee: 2.99,
      cuisine: 'إيطالي',
      address: '123 الشارع الرئيسي، الحسكة',
      isOpen: true,
      categories: ['بيتزا', 'إيطالي'],
      facebookUrl: 'https://facebook.com/pizzapalace',
      instagramUrl: 'https://instagram.com/pizzapalace',
      phone: '+9631122334455',
      latitude: 36.5046, // Al-Hasakah, Syria
      longitude: 40.7465,
    ),
    Restaurant(
      id: '2',
      name: 'بيت البرجر',
      description: 'برجر فاخر مع بطاطس مقلية',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      coverImage: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
      rating: 4.6,
      deliveryTime: 25,
      deliveryFee: 1.99,
      cuisine: 'أمريكي',
      address: '456 شارع أوك، المدينة',
      isOpen: true,
      categories: ['برجر', 'أمريكي'],
      facebookUrl: 'https://facebook.com/burgerhouse',
      instagramUrl: 'https://instagram.com/burgerhouse',
      phone: '+9631122334466',
    ),
    Restaurant(
      id: '3',
      name: 'ماستر سوشي',
      description: 'سوشي ولفائف يابانية طازجة',
      imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
      coverImage: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
      rating: 4.9,
      deliveryTime: 40,
      deliveryFee: 3.99,
      cuisine: 'ياباني',
      address: '789 شارع باين، المدينة',
      isOpen: true,
      categories: ['سوشي', 'ياباني'],
      facebookUrl: 'https://facebook.com/sushimaster',
      instagramUrl: 'https://instagram.com/sushimaster',
      phone: '+9631122334477',
    ),
    Restaurant(
      id: '4',
      name: 'ووك التنين',
      description: 'مأكولات صينية تقليدية',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.5,
      deliveryTime: 35,
      deliveryFee: 2.49,
      cuisine: 'صيني',
      address: '321 شارع إلم، المدينة',
      isOpen: false,
      categories: ['صيني'],
      facebookUrl: 'https://facebook.com/dragonwok',
      instagramUrl: 'https://instagram.com/dragonwok',
      phone: '+9631122334488',
    ),
  ];

  List<Restaurant> get restaurantsList {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    return localeProvider.isArabic() ? restaurantsAr : restaurants;
  }

  List<Restaurant> get filteredRestaurants {
    if (selectedCategory == 'All' || selectedCategory == 'الكل') {
      return restaurantsList;
    }
    return restaurantsList.where((restaurant) => 
      restaurant.categories.contains(selectedCategory)
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    if (!categoriesList.contains(selectedCategory)) {
      selectedCategory = categoriesList.first;
    }
    
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(l10n, localeProvider),
              const SizedBox(height: 20),
              _buildSearchBar(l10n),
              const SizedBox(height: 20),
              _buildCategories(l10n, localeProvider),
              const SizedBox(height: 20),
              _buildPromotionBanner(l10n),
              const SizedBox(height: 20),
              _buildSectionTitle(l10n.popularRestaurants, l10n),
              const SizedBox(height: 16),
              _buildRestaurantList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, LocaleProvider localeProvider) {
    return Consumer<AddressProvider>(
      builder: (context, addressProvider, child) {
        final defaultAddress = addressProvider.defaultAddress;
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deliverTo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _showAddressSelector(context, addressProvider),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        defaultAddress != null 
                            ? defaultAddress.shortAddress
                            : l10n.homeAddress,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                // Language toggle button
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: PopupMenuButton<String>(
                    icon: Icon(
                      Icons.language,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onSelected: (String value) {
                      localeProvider.changeLocale(value);
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'en',
                        child: Row(
                          children: [
                            Text('🇺🇸'),
                            const SizedBox(width: 8),
                            Text('English'),
                            if (localeProvider.getCurrentLanguage() == 'en')
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'ar',
                        child: Row(
                          children: [
                            Text('🇸🇦'),
                            const SizedBox(width: 8),
                            Text('العربية'),
                            if (localeProvider.getCurrentLanguage() == 'ar')
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Cart button - only show when logged in
                if (context.watch<AuthProvider>().isLoggedIn)
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CartScreen()),
                          );
                        },
                        icon: Icon(
                          Icons.shopping_cart_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Center(
                            child: Consumer<CartProvider>(
                              builder: (context, cart, child) {
                                return Text(
                                  cart.itemCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return CustomSearchBar(
      controller: _searchController,
      hintText: l10n.searchRestaurantsOrFood,
      onChanged: (value) {
        // Implement search functionality
      },
    );
  }

  Widget _buildCategories(AppLocalizations l10n, LocaleProvider localeProvider) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categoriesList.length,
        itemBuilder: (context, index) {
          return CategoryChip(
            label: categoriesList[index],
            isSelected: selectedCategory == (localeProvider.isArabic() ? categoriesAr[index] : categories[index]),
            onTap: () {
              setState(() {
                selectedCategory = localeProvider.isArabic() ? categoriesAr[index] : categories[index];
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildPromotionBanner(AppLocalizations l10n) {
    return const PromotionBanner();
  }

  Widget _buildSectionTitle(String title, AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: () {
            // View all restaurants
          },
          child: Text(
            l10n.seeAll,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredRestaurants.length,
      itemBuilder: (context, index) {
        final restaurant = filteredRestaurants[index];
        return RestaurantCard(
          restaurant: restaurant,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RestaurantScreen(
                  restaurant: restaurant,
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddressSelector(BuildContext context, AddressProvider addressProvider) {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    l10n.deliverTo,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            
            const Divider(height: 1),
            
            // Address list or empty state
            Expanded(
              child: addressProvider.addresses.isEmpty
                  ? _buildEmptyState(context, l10n)
                  : _buildAddressList(context, addressProvider, l10n),
            ),
            
            // Add new address button
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddAddressScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addNewAddress),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 60,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noAddressesYet,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addFirstAddressToContinue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressList(BuildContext context, AddressProvider addressProvider, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: addressProvider.addresses.length,
      itemBuilder: (context, index) {
        final address = addressProvider.addresses[index];
        final isDefault = addressProvider.defaultAddress?.id == address.id;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDefault 
                  ? Theme.of(context).colorScheme.primary 
                  : Colors.grey[300]!,
              width: isDefault ? 2 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (!isDefault) {
                  addressProvider.setDefaultAddress(address.id);
                }
                Navigator.of(context).pop();
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: isDefault 
                          ? Theme.of(context).colorScheme.primary 
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address.nickname,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDefault 
                                  ? Theme.of(context).colorScheme.primary 
                                  : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address.fullAddress,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (isDefault)
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    else
                      Icon(
                        Icons.radio_button_unchecked,
                        color: Colors.grey[400],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
