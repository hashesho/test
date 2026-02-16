import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uni_links/uni_links.dart';
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_popup.dart';
import 'screens/restaurant_screen.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/rating_provider.dart';
import '../providers/address_provider.dart';
import '../providers/restaurant_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/menu_provider.dart';
import '../providers/order_provider.dart';
import '../services/qr_scanner_service.dart';
import 'l10n/app_localizations.dart';
import 'screens/cart_screen.dart';

void main() {
  runApp(const MyApp());
}

class SplashWrapper extends StatelessWidget {
  const SplashWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RatingProvider()),
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return MaterialApp(
                title: 'StackFood Clone',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF0FD529),
                    brightness: Brightness.light,
                  ),
                  textTheme: GoogleFonts.poppinsTextTheme(),
                  useMaterial3: true,
                ),
                darkTheme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF0FD529),
                    brightness: Brightness.dark,
                    surface: const Color(0xFF121212), // Dimmer surface, less bright
                    onSurface: const Color(0xFFE0E0E0), // Dimmer text, less bright white
                    background: const Color(0xFF0A0A0A), // Even darker background
                    onBackground: const Color(0xFFE0E0E0), // Consistent dimmer text
                    primary: const Color(0xFF2E7D32), // Much dimmer green primary
                    onPrimary: const Color(0xFFE0E0E0), // Light text on dark green
                    secondary: const Color(0xFF4CAF50), // Medium green accent
                    onSecondary: const Color(0xFF000000), // Black text on green
                    tertiary: const Color(0xFF388E3C), // Dimmer tertiary green
                    onTertiary: const Color(0xFFE0E0E0), // Light text
                    error: const Color(0xFF8B0000), // Dimmer red error
                    onError: const Color(0xFFE0E0E0), // Light text on error
                  ),
                  textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
                    bodyLarge: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    bodyMedium: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    bodySmall: const TextStyle(color: Color(0xFF9E9E9E)), // Dimmer secondary text
                    headlineLarge: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    headlineMedium: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    headlineSmall: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    titleLarge: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    titleMedium: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                    titleSmall: const TextStyle(color: Color(0xFFE0E0E0)), // Dimmer text
                  ),
                  cardTheme: CardThemeData(
                    color: const Color(0xFF1A1A1A), // Slightly dimmer cards
                    elevation: 6, // Reduced elevation for less brightness
                    shadowColor: Colors.black.withOpacity(0.3), // Dimmer shadows
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16), // Keep modern rounded corners
                    ),
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32), // Dimmer green buttons
                      foregroundColor: const Color(0xFFE0E0E0), // Light text for contrast
                      elevation: 3, // Reduced elevation
                      shadowColor: const Color(0xFF2E7D32).withOpacity(0.2), // Dimmer shadow
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16), // Keep modern
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                  appBarTheme: const AppBarTheme(
                    backgroundColor: Color(0xFF121212), // Dimmer app bar
                    foregroundColor: Color(0xFFE0E0E0), // Dimmer text
                    elevation: 2, // Reduced elevation
                    shadowColor: Colors.black12, // Much dimmer shadow
                    centerTitle: true,
                    surfaceTintColor: Colors.transparent,
                  ),
                  scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Very dark background
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A), // Dimmer input background
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
                    ),
                    labelStyle: const TextStyle(color: Color(0xFF9E9E9E)), // Dimmer label text
                  ),
                  useMaterial3: true,
                ),
                themeMode: themeProvider.themeMode,
                locale: localeProvider.locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('en', 'US'),
                  Locale('ar', 'SA'),
                ],
                home: const AuthWrapper(),
              );
            },
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final QRScannerService _qrService = QRScannerService();
  String? _pendingDeepLink;

  @override
  void initState() {
    super.initState();
    
    // Only initialize deep links on mobile platforms
    if (!kIsWeb) {
      _qrService.initializeDeepLinkListener(_handleDeepLink);
      _checkInitialDeepLink();
    }
  }

  @override
  void dispose() {
    _qrService.dispose();
    super.dispose();
  }

  Future<void> _checkInitialDeepLink() async {
    try {
      final initialLink = await getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } catch (e) {
      print('Error checking initial deep link: $e');
    }
  }

  void _handleDeepLink(String deepLink) async {
    try {
      final result = await _qrService.parseQRContent(deepLink);
      
      if (result.action == QRScanAction.navigateToRestaurant && result.restaurant != null) {
        // Navigate to restaurant
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => RestaurantScreen(restaurant: result.restaurant!),
            ),
            (route) => false,
          );
        }
      }
    } catch (e) {
      print('Error handling deep link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: context.watch<LocaleProvider>().isArabic() 
          ? TextDirection.rtl 
          : TextDirection.ltr,
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          // Always show MainScreen, let it handle the auth state
          return const MainScreen();
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final int initialTabIndex;
  const MainScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;
  
  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
  }
  
  List<Widget> _getScreens() {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    
    if (isLoggedIn) {
      return [
        const HomeScreen(),
        const ExploreScreen(),
        const ProfileScreen(),
      ];
    } else {
      return [
        const HomeScreen(),
        const ExploreScreen(),
        const ProfileScreen(),
      ];
    }
  }
  
  void _handleLogout() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.logout();
    setState(() {
      _currentIndex = 0; // Go to home tab after logout
    });
  }
  
  List<BottomNavigationBarItem> _getBottomNavItems(AppLocalizations? l10n) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    
    if (isLoggedIn) {
      return [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: l10n?.home ?? 'Home',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.search_outlined),
          activeIcon: const Icon(Icons.search),
          label: l10n?.explore ?? 'Explore',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          activeIcon: const Icon(Icons.person),
          label: l10n?.person ?? 'Profile',
        ),
      ];
    } else {
      return [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: l10n?.home ?? 'Home',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.search_outlined),
          activeIcon: const Icon(Icons.search),
          label: l10n?.explore ?? 'Explore',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          activeIcon: const Icon(Icons.person),
          label: 'Sign In',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _getScreens(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) async {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            if (!authProvider.isLoggedIn && index == 2) {
              // Show auth popup when guest clicks Sign In tab
              final result = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) => const AuthPopup(),
              );
              
              // If user successfully signed in, update state and go to home
              if (result == true) {
                authProvider.login();
                setState(() {
                  _currentIndex = 0; // Go to home tab after sign-in
                });
              }
            } else {
              setState(() {
                _currentIndex = index;
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Colors.grey,
          items: _getBottomNavItems(l10n),
        ),
      ),
    );
  }
}
