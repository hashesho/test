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
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RatingProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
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
  bool _hasShownAuthPopup = false;
  
  @override
  void initState() {
    super.initState();
    // Show auth popup after a short delay if user is not logged in
    _showAuthPopupIfNeeded();
  }

  void _showAuthPopupIfNeeded() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    
    if (mounted && !_hasShownAuthPopup) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Show auth popup if user is not logged in
      if (!authProvider.isLoggedIn) {
        _hasShownAuthPopup = true;
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: true,
          builder: (context) => const AuthPopup(),
        );
        
        if (result == true && mounted) {
          authProvider.login();
        }
      }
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
