import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;
  final Color? iconColor;
  final double? iconSize;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
    this.iconColor,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize ?? 80,
              color: iconColor ?? Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionText!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyCartWidget extends StatelessWidget {
  final VoidCallback? onBrowseRestaurants;

  const EmptyCartWidget({
    super.key,
    this.onBrowseRestaurants,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.shopping_cart_outlined,
      title: 'Your cart is empty',
      subtitle: 'Add some delicious items from your favorite restaurants',
      actionText: 'Browse Restaurants',
      onAction: onBrowseRestaurants,
      iconColor: Theme.of(context).colorScheme.primary.withOpacity(0.6),
    );
  }
}

class EmptyOrdersWidget extends StatelessWidget {
  final VoidCallback? onOrderFood;

  const EmptyOrdersWidget({
    super.key,
    this.onOrderFood,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.receipt_long_outlined,
      title: 'No orders yet',
      subtitle: 'Start ordering from your favorite restaurants',
      actionText: 'Order Food',
      onAction: onOrderFood,
      iconColor: Colors.orange[400],
    );
  }
}

class EmptyFavoritesWidget extends StatelessWidget {
  final VoidCallback? onExploreRestaurants;

  const EmptyFavoritesWidget({
    super.key,
    this.onExploreRestaurants,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.favorite_border,
      title: 'No favorites yet',
      subtitle: 'Save your favorite restaurants for quick access',
      actionText: 'Explore Restaurants',
      onAction: onExploreRestaurants,
      iconColor: Colors.red[400],
    );
  }
}

class EmptySearchWidget extends StatelessWidget {
  final String? searchQuery;
  final VoidCallback? onClearSearch;

  const EmptySearchWidget({
    super.key,
    this.searchQuery,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      title: searchQuery != null ? 'No results found' : 'Search for restaurants',
      subtitle: searchQuery != null 
          ? 'Try searching with different keywords'
          : 'Find your favorite restaurants and dishes',
      actionText: searchQuery != null ? 'Clear Search' : null,
      onAction: onClearSearch,
      iconColor: Colors.blue[400],
    );
  }
}
