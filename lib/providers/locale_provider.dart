import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'locale';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguageCode = prefs.getString(_localeKey);
    
    if (savedLanguageCode != null) {
      // Use saved preference
      _locale = Locale(savedLanguageCode);
    } else {
      // Detect system language on first launch
      final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
      final systemLanguageCode = systemLocale.languageCode.toLowerCase();
      
      // Check if system language is Arabic
      if (systemLanguageCode.startsWith('ar')) {
        _locale = const Locale('ar');
      } else {
        _locale = const Locale('en');
      }
      
      // Save the detected locale
      await prefs.setString(_localeKey, _locale.languageCode);
    }
    
    notifyListeners();
  }

  Future<void> changeLocale(String languageCode) async {
    if (languageCode != _locale.languageCode) {
      _locale = Locale(languageCode);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
      notifyListeners();
    }
  }

  bool isArabic() => _locale.languageCode == 'ar';

  String getCurrentLanguage() => _locale.languageCode;
}
