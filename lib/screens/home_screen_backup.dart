import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/search_bar.dart';
import '../widgets/promotion_banner.dart';
import '../widgets/loading_states.dart';
import '../providers/locale_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/rating_provider.dart';
import '../providers/address_provider.dart';
import '../providers/restaurant_provider.dart';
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
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    
    // Initialize providers and load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RatingProvider>(context, listen: false).loadRatings();
      Provider.of<AddressProvider>(context, listen: false).loadAddresses();
      Provider.of<RestaurantProvider>(context, listen: false).loadRestaurants();
    });

    // Setup scroll listener for infinite scrolling
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= 
          _scrollController.position.maxScrollExtent - 200) {
        if (mounted) { // Add safety check
          _loadMoreRestaurants();
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreRestaurants() async {
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    if (!restaurantProvider.hasReachedEnd && !restaurantProvider.isLoading) {
      await restaurantProvider.loadRestaurants();
    }
  }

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

  Future<void> _onSearchChanged(String query) async {
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    await restaurantProvider.search(query);
  }

  Future<void> _onCategorySelected(String category) async {
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    await restaurantProvider.filterByCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    if (!categoriesList.contains(Provider.of<RestaurantProvider>(context, listen: false).selectedCategory)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onCategorySelected(categoriesList.first);
      });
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
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
                                padding: EdgeInsets.only(left: 8),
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
                                padding: EdgeInsets.only(left: 8),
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
      onChanged: _onSearchChanged,
    );
  }

  Widget _buildCategories(AppLocalizations l10n, LocaleProvider localeProvider) {
    return Consumer<RestaurantProvider>(
      builder: (context, restaurantProvider, child) {
        return SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categoriesList.length,
            itemBuilder: (context, index) {
              final category = categoriesList[index];
              return CategoryChip(
                label: category,
                isSelected: restaurantProvider.selectedCategory == category,
                onTap: () => _onCategorySelected(category),
              );
            },
          ),
        );
      },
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
    return Selector<RestaurantProvider, bool>(
      selector: (context, provider) => provider.isLoading && provider.restaurants.isEmpty,
      builder: (context, isLoading, child) {
        if (isLoading) {
          return LoadingStates.buildShimmerList(itemCount: 3);
        }
        
        return Selector<RestaurantProvider, String?>(
          selector: (context, provider) => provider.error,
          builder: (context, error, child) {
            if (error != null) {
              return LoadingStates.buildError(
                error: error,
                onRetry: () {
                  final provider = Provider.of<RestaurantProvider>(context, listen: false);
                  provider.refresh();
                },
              );
            }
            
            return Selector<RestaurantProvider, bool>(
              selector: (context, provider) => provider.restaurants.isEmpty,
              builder: (context, isEmpty, child) {
                if (isEmpty) {
                  return LoadingStates.buildEmpty(
                    message: 'No restaurants found',
                  );
                }
                
                return Consumer<RestaurantProvider>(
                  builder: (context, provider, child) {
                    final restaurants = provider.restaurants;
                    final hasReachedEnd = provider.hasReachedEnd;
                    
                    return RefreshIndicator(
                      onRefresh: () => provider.refresh(),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: restaurants.length + (hasReachedEnd ? 0 : 1),
                        itemBuilder: (context, index) {
                          if (index == restaurants.length) {
                            return LoadingStates.buildSmallLoadingIndicator();
                          }

                          final restaurant = restaurants[index];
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
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return SizedBox(
      height: 400,
      child: ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) => _buildRestaurantShimmer(),
      ),
    );
  }

  Widget _buildRestaurantShimmer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
              restaurantProvider.refresh();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No restaurants found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddressSelector(BuildContext context, AddressProvider addressProvider) {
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
                    icon: const Icon(Icons.check),
                  ),
                ],
              ),
            ),
            
            const Divider(height: 1),
            
            // Address list or empty state
            Expanded(
              child: addressProvider.addresses.isEmpty
                  ? _buildAddressEmptyState(context, l10n)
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

  Widget _buildAddressEmptyState(BuildContext context, AppLocalizations l10n) {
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
