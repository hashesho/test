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
import 'l10n/app_localizations.dart';
import 'screens/cart_screen.dart';

void main() {
  runApp(const SplashWrapper());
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
  bool _isLoggedIn = false;
  
  static _AuthWrapperState? of(BuildContext context) {
    return context.findAncestorStateOfType<_AuthWrapperState>();
  }
  
  void _handleLogin() {
    setState(() {
      _isLoggedIn = true;
    });
  }
  
  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }
  
  @override
  void initState() {
    super.initState();
    // Show auth popup after app loads
    Future.delayed(const Duration(milliseconds: 1000), () async {
      if (mounted) {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AuthPopup(),
        );
        
        if (result == true && mounted) {
          _handleLogin(); // Use the login handler instead of direct setState
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: context.watch<LocaleProvider>().isArabic() 
          ? TextDirection.rtl 
          : TextDirection.ltr,
      child: Builder(
        builder: (context) {
          return MainScreen(
            isLoggedIn: _isLoggedIn,
            onLogin: _handleLogin,
            onLogout: _handleLogout,
          );
        },
      ),
    );
  }
}

// Public class to access authentication state
class AuthState {
  static bool isLoggedIn(BuildContext context) {
    final authState = context.findAncestorStateOfType<_AuthWrapperState>();
    return authState?._isLoggedIn ?? false;
  }
  
  static void login(BuildContext context) {
    final authState = context.findAncestorStateOfType<_AuthWrapperState>();
    authState?._handleLogin();
  }
  
  static void logout(BuildContext context) {
    final authState = context.findAncestorStateOfType<_AuthWrapperState>();
    authState?._handleLogout();
  }
}

class MainScreen extends StatefulWidget {
  final int initialTabIndex;
  final bool isLoggedIn;
  final VoidCallback? onLogin;
  final VoidCallback? onLogout;
  const MainScreen({super.key, this.initialTabIndex = 0, this.isLoggedIn = false, this.onLogin, this.onLogout});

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
    if (widget.isLoggedIn) {
      return [
        HomeScreen(isLoggedIn: true, onLogin: widget.onLogin),
        const ExploreScreen(),
        ProfileScreen(isLoggedIn: true, onLogout: _handleLogout),
      ];
    } else {
      return [
        HomeScreen(isLoggedIn: false, onLogin: widget.onLogin),
        const ExploreScreen(),
        ProfileScreen(isLoggedIn: false, onLogout: _handleLogout),
      ];
    }
  }
  
  void _handleLogout() {
    if (widget.onLogout != null) {
      widget.onLogout!();
      setState(() {
        _currentIndex = 0; // Go to home tab after logout
      });
    }
  }
  
  List<BottomNavigationBarItem> _getBottomNavItems(AppLocalizations? l10n) {
    if (widget.isLoggedIn) {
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
            if (!widget.isLoggedIn && index == 2) {
              // Show auth popup when guest clicks Sign In tab
              final result = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) => const AuthPopup(),
              );
              
              // If user successfully signed in, update state and go to home
              if (result == true) {
                if (widget.onLogin != null) {
                  widget.onLogin!(); // This will trigger AuthWrapper to set login state
                  setState(() {
                    _currentIndex = 0; // Go to home tab after sign-in
                  });
                }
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
