import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_popup.dart';
import 'providers/cart_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/rating_provider.dart';
import 'providers/address_provider.dart';
import 'providers/user_profile_provider.dart';
import 'l10n/app_localizations.dart';
import 'screens/firebase_test_screen.dart';
import 'screens/simple_test_screen.dart';
import 'services/firebase_service.dart';
import 'utils/offline_manager.dart';
import 'services/notification_service.dart';
 
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  await OfflineManager().initialize();
  await NotificationService().initialize();
  runApp(const LaqilyApp());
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

class LaqilyApp extends StatelessWidget {
  const LaqilyApp ({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (context) => AuthProvider(
          cartProvider: Provider.of<CartProvider>(context, listen: false),
          userProfileProvider: Provider.of<UserProfileProvider>(context, listen: false),
          addressProvider: Provider.of<AddressProvider>(context, listen: false),
        )),
        ChangeNotifierProvider(create: (_) => RatingProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            title: 'Laqily',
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
              ),
              textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
              useMaterial3: true,
            ),
            themeMode: ThemeMode.light,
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
  @override
  void initState() {
    super.initState();
    // Removed auto-popup - authentication should be user-triggered only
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
        const FirebaseTestScreen(), // Database setup screen
        const SimpleTestScreen(),   // Role test screen
      ];
    } else {
      return [
        const HomeScreen(),
        const ExploreScreen(),
        const ProfileScreen(),
        const FirebaseTestScreen(), // Database setup screen
        const SimpleTestScreen(),   // Role test screen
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
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings),
          label: 'Database',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_search_outlined),
          activeIcon: const Icon(Icons.person_search),
          label: 'Role Test',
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
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_outlined),
          activeIcon: const Icon(Icons.settings),
          label: 'Database',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_search_outlined),
          activeIcon: const Icon(Icons.person_search),
          label: 'Role Test',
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
