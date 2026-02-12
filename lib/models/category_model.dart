import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../utils/category_icons.dart';

class CategoryModel {
  final String id;
  final String name;
  final String? icon;
  final int itemCount;
  final bool isPopular;
  final bool isSpecial;
  final Color? color;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.itemCount = 0,
    this.isPopular = false,
    this.isSpecial = false,
    this.color,
  });

  factory CategoryModel.fromFoodItems(String categoryName, List<FoodItem> items, {bool isSpecial = false}) {
    final categoryItems = items.where((item) => 
        categoryName == 'All' || item.category == categoryName
    ).toList();
    
    return CategoryModel(
      id: categoryName.toLowerCase().replaceAll(' ', '_'),
      name: categoryName,
      icon: _getIconName(categoryName),
      itemCount: categoryItems.length,
      isPopular: _isPopularCategory(categoryName, items),
      isSpecial: isSpecial,
    );
  }

  static String _getIconName(String categoryName) {
    final iconMap = {
      'All': 'restaurant_menu',
      'Pizza': 'local_pizza',
      'Burger': 'lunch_dining',
      'Sushi': 'set_meal',
      'Chinese': 'ramen_dining',
      'Italian': 'local_pizza',
      'Mexican': 'tapas',
      'Indian': 'rice_bowl',
      'Thai': 'egg_alt',
      'Popular': 'trending_up',
      'Nearby': 'location_on',
    };
    
    return iconMap[categoryName] ?? 'restaurant';
  }

  static bool _isPopularCategory(String categoryName, List<FoodItem> items) {
    if (categoryName == 'All') return false;
    
    final categoryItems = items.where((item) => item.category == categoryName).toList();
    if (categoryItems.isEmpty) return false;
    
    // Consider category popular if average rating > 4.0 or has > 5 items
    final avgRating = categoryItems.fold(0.0, (sum, item) => sum + item.rating) / categoryItems.length;
    return avgRating > 4.0 || categoryItems.length > 5;
  }

  static List<CategoryModel> createCategoryList(List<FoodItem> items, BuildContext context) {
    final categories = <String>{'All'};
    
    // Extract unique categories from food items
    for (final item in items) {
      categories.add(item.category);
    }
    
    final categoryList = categories.map((category) => 
      CategoryModel.fromFoodItems(category, items)
    ).toList();
    
    // Apply smart sorting
    return _sortCategories(categoryList);
  }

  static List<CategoryModel> sortCategories(List<CategoryModel> categories) {
    // Separate into groups
    final all = categories.where((c) => c.name == 'All').firstOrNull;
    final popular = categories.where((c) => c.name == 'Popular').firstOrNull;
    final nearby = categories.where((c) => c.name == 'Nearby').firstOrNull;
    
    // Restaurant-specific categories (excluding special categories)
    final restaurantCategories = categories
        .where((c) => !c.isSpecial && c.name != 'All')
        .toList()
        ..sort((a, b) => a.name.compareTo(b.name)); // Alphabetical order
    
    // Build final list with fixed order
    final result = <CategoryModel>[];
    
    // Always add "All" first
    if (all != null) result.add(all);
    
    // Add "Popular" second if it exists
    if (popular != null) result.add(popular);
    
    // Add restaurant-specific categories
    result.addAll(restaurantCategories);
    
    // Add "Nearby" last if it exists
    if (nearby != null) result.add(nearby);
    
    return result;
  }

  static List<CategoryModel> _sortCategories(List<CategoryModel> categories) {
    return sortCategories(categories);
  }
}
