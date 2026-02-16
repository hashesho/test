import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/search_bar.dart';
import '../widgets/promotion_banner.dart';
import '../widgets/loading_states.dart';
import '../providers/locale_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/address_provider.dart';
import '../providers/restaurant_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/error_handler.dart';
import 'restaurant_screen.dart';
import 'cart_screen.dart';
import 'add_address_screen.dart';
import 'qr_scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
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
        _loadMoreRestaurants();
      }
    });
    
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RestaurantProvider>(context, listen: false).loadRestaurants();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreRestaurants() async {
    try {
      final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
      if (!restaurantProvider.hasReachedEnd && !restaurantProvider.isLoading) {
        await restaurantProvider.loadRestaurants();
      }
    } catch (e) {
      AppErrorHandler.handleError(context, e);
    }
  }

  Future<void> _onSearchChanged(String query) async {
    try {
      final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
      await restaurantProvider.search(query);
    } catch (e) {
      AppErrorHandler.handleError(context, e);
    }
  }

  Future<void> _onCategorySelected(String category) async {
    try {
      final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
      await restaurantProvider.filterByCategory(category);
    } catch (e) {
      AppErrorHandler.handleError(context, e);
    }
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
          child: Column(
            children: [
              _buildHeader(l10n, localeProvider),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildSearchBar(l10n),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildCategories(l10n, localeProvider),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildPromotionBanner(l10n),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildSectionTitle(l10n.recommendedRestaurants, l10n),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Restaurant List',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Coming Soon',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, LocaleProvider localeProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Address selector on the left
          Consumer<AddressProvider>(
            builder: (context, addressProvider, child) {
              return ElevatedButton.icon(
                onPressed: () => _showAddressSelector(context, addressProvider),
                icon: Icon(
                  Icons.location_on,
                  color: Theme.of(context).colorScheme.primary,
                  size: 18,
                ),
                label: addressProvider.addresses.isEmpty
                    ? Text(
                        l10n.homeAddress,
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      )
                    : Text(
                        addressProvider.defaultAddress?.shortAddress ??
                        addressProvider.addresses.first.shortAddress,
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
              );
            },
          ),
          const Spacer(),
          // Right side controls
          Row(
            children: [
              // QR Scanner button
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => QRScannerScreen(),
                    ),
                  );
                },
                icon: Icon(
                  Icons.qr_code_scanner,
                  color: Theme.of(context).colorScheme.primary,
                ),
                tooltip: 'Scan QR Code',
              ),
              // Language selector
              PopupMenuButton<String>(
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
                        const Text('🇺🇸'),
                        const SizedBox(width: 8),
                        Text(l10n.english),
                        if (localeProvider.getCurrentLanguage() == 'en')
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.check,
                              color: Colors.green,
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
                        const Text('SY'),
                        const SizedBox(width: 8),
                        Text(l10n.arabic),
                        if (localeProvider.getCurrentLanguage() == 'ar')
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.check,
                              color: Colors.green,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              // Cart button - always show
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
      ),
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

  Widget _buildAddressEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 60,
            color: Colors.grey,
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
                      const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                      )
                    else
                      const Icon(
                        Icons.radio_button_unchecked,
                        color: Colors.grey,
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
                    style: GoogleFonts.poppins(
                      fontSize: 16,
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
}
