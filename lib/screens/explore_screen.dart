import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_card.dart';
import '../providers/locale_provider.dart';
import '../l10n/app_localizations.dart';
import 'restaurant_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';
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
      address: '789 Pine St, City',
      isOpen: true,
      categories: ['Sushi', 'Japanese'],
      facebookUrl: 'https://facebook.com/sushimaster',
      instagramUrl: 'https://instagram.com/sushimaster',
      phone: '+9631122334477',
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
      address: '321 Elm St, City',
      isOpen: false,
      categories: ['Chinese'],
      facebookUrl: 'https://facebook.com/dragonwok',
      instagramUrl: 'https://instagram.com/dragonwok',
      phone: '+9631122334488',
    ),
    Restaurant(
      id: '5',
      name: 'Taco Fiesta',
      description: 'Authentic Mexican street food',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.7,
      deliveryTime: 30,
      deliveryFee: 2.49,
      cuisine: 'Mexican',
      address: '555 Maple St, City',
      isOpen: true,
      categories: ['Mexican'],
      facebookUrl: 'https://facebook.com/tacofiesta',
      instagramUrl: 'https://instagram.com/tacofiesta',
      phone: '+9631122334499',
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
      address: '123 الشارع الرئيسي، المدينة',
      isOpen: true,
      categories: ['بيتزا', 'إيطالي'],
      facebookUrl: 'https://facebook.com/pizzapalace',
      instagramUrl: 'https://instagram.com/pizzapalace',
      phone: '+9631122334455',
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
    Restaurant(
      id: '5',
      name: 'تاكو فييستا',
      description: 'طعام شارع مكسيكي أصيل',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      coverImage: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      rating: 4.7,
      deliveryTime: 30,
      deliveryFee: 2.49,
      cuisine: 'مكسيكي',
      address: '555 شارع مابل، المدينة',
      isOpen: true,
      categories: ['مكسيكي'],
      facebookUrl: 'https://facebook.com/tacofiesta',
      instagramUrl: 'https://instagram.com/tacofiesta',
      phone: '+9631122334499',
    ),
  ];

  List<Restaurant> get restaurantsList {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    return localeProvider.isArabic() ? restaurantsAr : restaurants;
  }

  List<Restaurant> get filteredRestaurants {
    var filtered = restaurantsList.where((restaurant) => 
      selectedCategory == 'All' || restaurant.categories.contains(selectedCategory)
    ).toList();

    switch (selectedSort) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'deliveryTime':
        filtered.sort((a, b) => a.deliveryTime.compareTo(b.deliveryTime));
        break;
      case 'deliveryFee':
        filtered.sort((a, b) => a.deliveryFee.compareTo(b.deliveryFee));
        break;
      case 'distance':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    const legacySortMap = {
      'Rating': 'rating',
      'Delivery Time': 'deliveryTime',
      'Delivery Fee': 'deliveryFee',
      'Distance': 'distance',
      'التقييم': 'rating',
      'وقت التوصيل': 'deliveryTime',
      'رسوم التوصيل': 'deliveryFee',
      'المسافة': 'distance',
    };

    if (legacySortMap.containsKey(selectedSort)) {
      selectedSort = legacySortMap[selectedSort]!;
    }

    if (!categoriesList.contains(selectedCategory)) {
      selectedCategory = categoriesList.first;
    }

    if (!sortKeys.contains(selectedSort)) {
      selectedSort = sortKeys.first;
    }
    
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
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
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

  Widget _buildCategoryFilter(AppLocalizations l10n) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categoriesList.length,
        itemBuilder: (context, index) {
          final category = categoriesList[index];
          final isSelected = selectedCategory == (localeProvider.isArabic() ? categoriesAr[index] : categories[index]);
          
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  selectedCategory = localeProvider.isArabic() ? categoriesAr[index] : categories[index];
                });
              },
              backgroundColor: Colors.grey[200],
              selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              checkmarkColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortFilter(AppLocalizations l10n) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            '${l10n.sortBy}:',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedSort,
                  isExpanded: true,
                  items: sortKeys.asMap().entries.map((entry) {
                    final index = entry.key;
                    final sortKey = entry.value;
                    return DropdownMenuItem(
                      value: sortKey,
                      child: Text(sortLabels[index]),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedSort = value;
                      });
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantList() {
    if (filteredRestaurants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_outlined,
              size: 80,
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
              'Try adjusting your filters',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredRestaurants.length,
      itemBuilder: (context, index) {
        final restaurant = filteredRestaurants[index];
        return RestaurantCard(
          restaurant: restaurant,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RestaurantScreen(restaurant: restaurant),
              ),
            );
          },
        );
      },
    );
  }
}
