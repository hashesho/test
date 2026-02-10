import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_card.dart';
import '../providers/locale_provider.dart';
import '../providers/restaurant_provider.dart';
import '../widgets/loading_states.dart';
import '../l10n/app_localizations.dart';
import 'restaurant_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String selectedSort = 'rating';
  
  final List<String> categories = [
    'All', 'Pizza', 'Burger', 'Sushi', 'Chinese', 'Italian', 'Mexican', 'Indian', 'Thai'
  ];

  final List<String> categoriesAr = [
    'الكل', 'بيتزا', 'برجر', 'سوشي', 'صيني', 'إيطالي', 'مكسيكي', 'هندي', 'تايلاندي'
  ];

  final List<String> sortKeys = ['rating', 'deliveryTime', 'deliveryFee', 'distance'];

  List<String> get sortLabels {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.rating,
      l10n.deliveryTime,
      l10n.deliveryFee,
      l10n.distance,
    ];
  }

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
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    if (!restaurantProvider.hasReachedEnd && !restaurantProvider.isLoading) {
      await restaurantProvider.loadRestaurants();
    }
  }

  Future<void> _onSearchChanged(String query) async {
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    await restaurantProvider.search(query);
  }

  Future<void> _onCategorySelected(String category) async {
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    await restaurantProvider.filterByCategory(category);
  }

  Future<void> _onSortChanged(String sortKey) async {
    setState(() {
      selectedSort = sortKey;
    });
    final restaurantProvider = Provider.of<RestaurantProvider>(context, listen: false);
    await restaurantProvider.sortRestaurants(sortKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(l10n),
            _buildSearchBar(l10n),
            _buildFilters(l10n),
            Expanded(
              child: _buildRestaurantList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            l10n.search,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: l10n.searchRestaurantsOrFood,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.tune,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          onChanged: _onSearchChanged,
        ),
      ),
    );
  }

  Widget _buildFilters(AppLocalizations l10n) {
    return Column(
      children: [
        _buildCategoryFilter(l10n),
        _buildSortFilter(l10n),
      ],
    );
  }

  Widget _buildRestaurantList() {
    return Consumer<RestaurantProvider>(
      builder: (context, restaurantProvider, child) {
        if (restaurantProvider.isLoading && restaurantProvider.restaurants.isEmpty) {
          return LoadingStates.buildShimmerList(itemCount: 3);
        }

        if (restaurantProvider.error != null) {
          return LoadingStates.buildError(
            error: restaurantProvider.error!,
            onRetry: () => restaurantProvider.refresh(),
          );
        }

        if (restaurantProvider.restaurants.isEmpty) {
          return LoadingStates.buildEmpty(
            message: 'No restaurants found',
          );
        }

        return RefreshIndicator(
          onRefresh: () => restaurantProvider.refresh(),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: restaurantProvider.restaurants.length + (restaurantProvider.hasReachedEnd ? 0 : 1),
            itemBuilder: (context, index) {
              if (index == restaurantProvider.restaurants.length) {
                return LoadingStates.buildSmallLoadingIndicator();
              }

              final restaurant = restaurantProvider.restaurants[index];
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
  }
  Widget _buildCategoryFilter(AppLocalizations l10n) {
    return Consumer<RestaurantProvider>(
      builder: (context, restaurantProvider, child) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Categories',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categoriesList.length,
                  itemBuilder: (context, index) {
                    final category = categoriesList[index];
                    final isSelected = restaurantProvider.selectedCategory == category;
                    
                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _onCategorySelected(category),
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected 
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey[300]!,
                                width: 1.5,
                              ),
                              boxShadow: isSelected ? [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ] : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              category,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildSortFilter(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Sort by',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sortLabels.length,
              itemBuilder: (context, index) {
                final sortKey = sortKeys[index];
                final sortLabel = sortLabels[index];
                final isSelected = selectedSort == sortKey;
                
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _onSortChanged(sortKey),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? Theme.of(context).colorScheme.primary
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected 
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300]!,
                            width: 1.5,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ] : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getSortIcon(sortKey),
                              size: 16,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              sortLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getSortIcon(String sortKey) {
    switch (sortKey) {
      case 'rating':
        return Icons.star;
      case 'deliveryTime':
        return Icons.access_time;
      case 'deliveryFee':
        return Icons.local_shipping;
      case 'distance':
        return Icons.location_on;
      default:
        return Icons.sort;
    }
  }
}
