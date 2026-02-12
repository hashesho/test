import 'package:flutter/material.dart';

class CategoryIcons {
  static const Map<String, IconData> _categoryIcons = {
    'All': Icons.restaurant_menu,
    'Pizza': Icons.local_pizza,
    'Burger': Icons.lunch_dining,
    'Sushi': Icons.set_meal,
    'Chinese': Icons.ramen_dining,
    'Italian': Icons.local_pizza,
    'Mexican': Icons.tapas,
    'Indian': Icons.rice_bowl,
    'Thai': Icons.egg_alt,
    'Popular': Icons.trending_up,
    'Nearby': Icons.location_on,
    'Salad': Icons.eco,
    'Dessert': Icons.cake,
    'Drinks': Icons.local_bar,
    'Seafood': Icons.set_meal,
    'Vegetarian': Icons.eco,
    'Vegan': Icons.spa,
    'Healthy': Icons.fitness_center,
    'Fast Food': Icons.fastfood,
    'Breakfast': Icons.free_breakfast,
    'Lunch': Icons.lunch_dining,
    'Dinner': Icons.dinner_dining,
    'Snacks': Icons.cookie,
    'BBQ': Icons.outdoor_grill,
    'Sandwich': Icons.lunch_dining,
    'Pasta': Icons.ramen_dining,
    'Soup': Icons.soup_kitchen,
  };

  static IconData getIcon(String categoryName) {
    return _categoryIcons[categoryName] ?? Icons.restaurant;
  }

  static String getIconAssetPath(String categoryName) {
    // For custom SVG icons if needed in future
    return 'assets/icons/categories/${categoryName.toLowerCase()}.svg';
  }

  static Color getCategoryColor(String categoryName, BuildContext context) {
    final colors = {
      'All': Theme.of(context).primaryColor,
      'Pizza': Colors.red[400]!,
      'Burger': Colors.orange[400]!,
      'Sushi': Colors.purple[400]!,
      'Chinese': Colors.red[600]!,
      'Italian': Colors.green[400]!,
      'Mexican': Colors.amber[600]!,
      'Indian': Colors.orange[600]!,
      'Thai': Colors.teal[400]!,
      'Popular': Colors.pink[400]!,
      'Nearby': Colors.blue[400]!,
      'Salad': Colors.green[500]!,
      'Dessert': Colors.pink[300]!,
      'Drinks': Colors.blue[300]!,
      'Seafood': Colors.blue[600]!,
      'Vegetarian': Colors.green[600]!,
      'Vegan': Colors.green[700]!,
      'Healthy': Colors.lime[600]!,
      'Fast Food': Colors.orange[500]!,
      'Breakfast': Colors.yellow[600]!,
      'Lunch': Colors.orange[400]!,
      'Dinner': Colors.purple[400]!,
      'Snacks': Colors.brown[400]!,
      'BBQ': Colors.red[700]!,
      'Sandwich': Colors.amber[400]!,
      'Pasta': Colors.yellow[700]!,
      'Soup': Colors.orange[300]!,
    };
    
    return colors[categoryName] ?? Colors.grey[400]!;
  }
}
