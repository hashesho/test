# StackFood Clone - Food Delivery App

A complete Flutter food delivery application clone inspired by StackFood, featuring multi-restaurant support, real-time ordering, and modern UI design.

## Features

### Customer App
- **Restaurant Discovery**: Browse and search restaurants by cuisine, rating, and delivery time
- **Menu Browsing**: View detailed menus with food items, prices, and descriptions
- **Shopping Cart**: Add items to cart with quantity management and special instructions
- **Checkout Process**: Multiple payment methods, delivery address selection, and order summary
- **Order Tracking**: Real-time order status updates and delivery tracking
- **User Profile**: Order history, saved addresses, and account settings

### Key Features
- **Modern UI Design**: Clean, intuitive interface with Material Design 3
- **Restaurant Management**: Multiple restaurants with different cuisines
- **Search & Filter**: Advanced search and filtering options
- **Cart System**: Full shopping cart functionality with item management
- **Checkout Flow**: Complete checkout process with payment options
- **Responsive Design**: Works on different screen sizes

## Screens

### 1. Home Screen
- Location selector for delivery address
- Search bar for restaurants and food
- Category filters (Pizza, Burger, Sushi, etc.)
- Featured restaurants carousel
- Popular restaurants list
- Shopping cart access with item count

### 2. Search/Explore Screen
- Advanced search functionality
- Category filtering
- Sort options (Rating, Delivery Time, Fee, Distance)
- Restaurant listings with detailed information
- Real-time filtering and sorting

### 3. Restaurant Screen
- Restaurant header with cover image and details
- Menu categories and food items
- Food item cards with images and descriptions
- Add to cart functionality
- Floating cart button with total

### 4. Cart Screen
- Cart item management
- Quantity adjustment
- Special instructions
- Order summary with pricing
- Checkout button

### 5. Checkout Screen
- Delivery address selection
- Payment method options
- Order instructions
- Final order summary
- Place order functionality

### 6. Profile Screen
- User information
- Order history
- Saved addresses
- App settings

## Technical Architecture

### State Management
- **Provider**: For cart state management and global state

### Models
- **Restaurant**: Restaurant information, ratings, delivery details
- **FoodItem**: Menu items with variations and options
- **CartItem**: Cart items with quantity and customizations
- **Order**: Order tracking and status management

### Widgets
- **RestaurantCard**: Reusable restaurant listing card
- **FoodItemCard**: Food item display with add to cart
- **CartItemCard**: Cart item with quantity controls
- **CategoryChip**: Category filter chips
- **SearchBar**: Custom search input
- **PromotionBanner**: Promotional content display

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  google_fonts: ^6.1.0
  font_awesome_flutter: ^10.6.0
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  badges: ^3.1.2
  intl: ^0.18.1
  provider: ^6.1.1
  shared_preferences: ^2.2.2
  http: ^1.1.0
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)

### Installation

1. Clone or download this project
2. Navigate to the project directory
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Build for Production

```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## Project Structure

```
lib/
├── main.dart                    # App entry point with providers
├── models/                      # Data models
│   ├── restaurant.dart          # Restaurant model
│   ├── food_item.dart          # Food item model
│   ├── cart_item.dart          # Cart item model
│   └── order.dart              # Order model
├── providers/                   # State management
│   └── cart_provider.dart      # Cart state management
├── screens/                     # Screen components
│   ├── home_screen.dart        # Home screen
│   ├── explore_screen.dart     # Search/explore screen
│   ├── restaurant_screen.dart  # Restaurant details
│   ├── cart_screen.dart        # Shopping cart
│   ├── checkout_screen.dart    # Checkout process
│   └── profile_screen.dart     # User profile
└── widgets/                     # Reusable widgets
    ├── restaurant_card.dart    # Restaurant listing card
    ├── food_item_card.dart     # Food item card
    ├── cart_item_card.dart     # Cart item card
    ├── category_chip.dart      # Category filter
    ├── search_bar.dart         # Search input
    ├── promotion_banner.dart   # Promotional banner
    └── add_to_cart_button.dart # Floating cart button
```

## Key Features Implementation

### Restaurant Discovery
- Multiple restaurants with different cuisines
- Real-time search and filtering
- Rating and delivery information
- Open/closed status indicators

### Shopping Cart
- Add/remove items with quantity controls
- Special instructions for each item
- Real-time price calculation
- Persistent cart state

### Checkout Process
- Multiple delivery addresses
- Various payment methods
- Order summary with taxes and fees
- Order confirmation

### UI/UX Features
- Smooth animations and transitions
- Loading states with shimmer effects
- Error handling and empty states
- Responsive design for all screen sizes

## Future Enhancements

- [ ] Real-time order tracking
- [ ] Push notifications
- [ ] Payment gateway integration
- [ ] User authentication
- [ ] Restaurant owner panel
- [ ] Delivery driver app
- [ ] Rating and review system
- [ ] Wishlist/favorites
- [ ] Promo codes and discounts
- [ ] Live chat support

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source and available under the [MIT License](LICENSE).

## Support

If you have any questions or need help, please open an issue on GitHub.
