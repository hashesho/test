import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations? _instance;

  static AppLocalizations get instance => _instance!;

  // Home Screen
  String get deliverTo => locale.languageCode == 'ar' ? 'التوصيل إلى' : 'Deliver to';
  String get homeAddress => locale.languageCode == 'ar' ? 'العنوان الرئيسي' : 'Home Address';
  String get searchRestaurantsOrFood => locale.languageCode == 'ar' ? 'البحث عن مطاعم أو طعام...' : 'Search restaurants or food...';
  String get popularRestaurants => locale.languageCode == 'ar' ? 'المطاعم الشائعة' : 'Popular Restaurants';
  String get seeAll => locale.languageCode == 'ar' ? 'عرض الكل' : 'See all';
  String get off => locale.languageCode == 'ar' ? 'خصم' : 'OFF';
  String get onYourFirstOrder => locale.languageCode == 'ar' ? 'على طلبك الأول' : 'On your first order';
  String get orderNow => locale.languageCode == 'ar' ? 'اطلب الآن' : 'Order Now';

  // Categories
  String get all => locale.languageCode == 'ar' ? 'الكل' : 'All';
  String get pizza => locale.languageCode == 'ar' ? 'بيتزا' : 'Pizza';
  String get burger => locale.languageCode == 'ar' ? 'برجر' : 'Burger';
  String get sushi => locale.languageCode == 'ar' ? 'سوشي' : 'Sushi';
  String get chinese => locale.languageCode == 'ar' ? 'صيني' : 'Chinese';
  String get italian => locale.languageCode == 'ar' ? 'إيطالي' : 'Italian';
  String get mexican => locale.languageCode == 'ar' ? 'مكسيكي' : 'Mexican';
  String get indian => locale.languageCode == 'ar' ? 'هندي' : 'Indian';
  String get thai => locale.languageCode == 'ar' ? 'تايلاندي' : 'Thai';

  // Restaurant Details
  String get menu => locale.languageCode == 'ar' ? 'القائمة' : 'Menu';
  String get info => locale.languageCode == 'ar' ? 'معلومات' : 'Info';
  String get reviews => locale.languageCode == 'ar' ? 'التقييمات' : 'Reviews';
  String get open => locale.languageCode == 'ar' ? 'مفتوح' : 'Open';
  String get closed => locale.languageCode == 'ar' ? 'مغلق' : 'Closed';
  String get deliveryTime => locale.languageCode == 'ar' ? 'وقت التوصيل' : 'Delivery Time';
  String get deliveryFee => locale.languageCode == 'ar' ? 'رسوم التوصيل' : 'Delivery Fee';
  String get distance => locale.languageCode == 'ar' ? 'المسافة' : 'Distance';
  String get min => locale.languageCode == 'ar' ? 'دقيقة' : 'min';
  String get km => locale.languageCode == 'ar' ? 'كم' : 'km';

  // Cart
  String get cart => locale.languageCode == 'ar' ? 'السلة' : 'Cart';
  String get yourCartIsEmpty => locale.languageCode == 'ar' ? 'سلتك فارغة' : 'Your cart is empty';
  String get addItemsFromRestaurants => locale.languageCode == 'ar' ? 'أضف عناصر من المطاعم للبدء' : 'Add items from restaurants to get started';
  String get browseRestaurants => locale.languageCode == 'ar' ? 'تصفح المطاعم' : 'Browse Restaurants';
  String get quantity => locale.languageCode == 'ar' ? 'الكمية' : 'Quantity';
  String get add => locale.languageCode == 'ar' ? 'أضف' : 'Add';
  String get remove => locale.languageCode == 'ar' ? 'إزالة' : 'Remove';
  String get note => locale.languageCode == 'ar' ? 'ملاحظة' : 'Note';
  String get viewCart => locale.languageCode == 'ar' ? 'عرض السلة' : 'View Cart';

  // Checkout
  String get checkout => locale.languageCode == 'ar' ? 'الدفع' : 'Checkout';
  String get deliveryAddress => locale.languageCode == 'ar' ? 'عنوان التوصيل' : 'Delivery Address';
  String get addNewAddress => locale.languageCode == 'ar' ? 'إضافة عنوان جديد' : 'Add New Address';
  String get paymentMethod => locale.languageCode == 'ar' ? 'طريقة الدفع' : 'Payment Method';
  String get cashOnDelivery => locale.languageCode == 'ar' ? 'الدفع عند الاستلام' : 'Cash on Delivery';
  String get creditDebitCard => locale.languageCode == 'ar' ? 'بطاقة ائتمان/خصم' : 'Credit/Debit Card';
  String get digitalWallet => locale.languageCode == 'ar' ? 'محفظة رقمية' : 'Digital Wallet';
  String get orderInstructions => locale.languageCode == 'ar' ? 'تعليمات الطلب' : 'Order Instructions';
  String get addSpecialInstructions => locale.languageCode == 'ar' ? 'أضف تعليمات خاصة لطلبك...' : 'Add any special instructions for your order...';
  String get orderSummary => locale.languageCode == 'ar' ? 'ملخص الطلب' : 'Order Summary';
  String get subtotal => locale.languageCode == 'ar' ? 'المجموع الفرعي' : 'Subtotal';
  String get tax => locale.languageCode == 'ar' ? 'الضريبة' : 'Tax';
  String get total => locale.languageCode == 'ar' ? 'الإجمالي' : 'Total';
  String get placeOrder => locale.languageCode == 'ar' ? 'تأكيد الطلب' : 'Place Order';
  String get estimatedDelivery => locale.languageCode == 'ar' ? 'التوصيل المتوقع' : 'Estimated delivery';

  // Order Success
  String get orderPlaced => locale.languageCode == 'ar' ? 'تم تأكيد الطلب!' : 'Order Placed!';
  String get orderSuccessMessage => locale.languageCode == 'ar' ? 'تم تأكيد طلبك بنجاح وسيتم توصيله خلال 30-45 دقيقة.' : 'Your order has been successfully placed and will be delivered in 30-45 minutes.';
  String get trackOrder => locale.languageCode == 'ar' ? 'تتبع الطلب' : 'Track Order';

  // Search/Explore
  String get search => locale.languageCode == 'ar' ? 'البحث' : 'Search';
  String get sortBy => locale.languageCode == 'ar' ? 'ترتيب حسب' : 'Sort by';
  String get rating => locale.languageCode == 'ar' ? 'التقييم' : 'Rating';
  String get noRestaurantsFound => locale.languageCode == 'ar' ? 'لم يتم العثور على مطاعم' : 'No restaurants found';
  String get tryAdjustingFilters => locale.languageCode == 'ar' ? 'حاول تعديل الفلاتر' : 'Try adjusting your filters';

  // Profile
  String get profile => locale.languageCode == 'ar' ? 'الملف الشخصي' : 'Profile';
  String get welcomeBack => locale.languageCode == 'ar' ? 'مرحباً بعودتك' : 'Welcome back';
  String get projects => locale.languageCode == 'ar' ? 'المشاريع' : 'Projects';
  String get following => locale.languageCode == 'ar' ? 'المتابعون' : 'Following';
  String get likes => locale.languageCode == 'ar' ? 'الإعجابات' : 'Likes';
  String get menuItems => locale.languageCode == 'ar' ? 'عناصر القائمة' : 'Menu Items';
  String get settings => locale.languageCode == 'ar' ? 'الإعدادات' : 'Settings';
  String get notifications => locale.languageCode == 'ar' ? 'الإشعارات' : 'Notifications';
  String get privacy => locale.languageCode == 'ar' ? 'الخصوصية' : 'Privacy';
  String get helpSupport => locale.languageCode == 'ar' ? 'المساعدة والدعم' : 'Help & Support';
  String get about => locale.languageCode == 'ar' ? 'حول' : 'About';
  String get signOut => locale.languageCode == 'ar' ? 'تسجيل الخروج' : 'Sign Out';

  // Bottom Navigation
  String get home => locale.languageCode == 'ar' ? 'الرئيسية' : 'Home';
  String get explore => locale.languageCode == 'ar' ? 'استكشف' : 'Explore';
  String get person => locale.languageCode == 'ar' ? 'شخصي' : 'Profile';

  // Common
  String get loading => locale.languageCode == 'ar' ? 'جاري التحميل...' : 'Loading...';
  String get error => locale.languageCode == 'ar' ? 'خطأ' : 'Error';
  String get retry => locale.languageCode == 'ar' ? 'إعادة المحاولة' : 'Retry';
  String get cancel => locale.languageCode == 'ar' ? 'إلغاء' : 'Cancel';
  String get confirm => locale.languageCode == 'ar' ? 'تأكيد' : 'Confirm';
  String get save => locale.languageCode == 'ar' ? 'حفظ' : 'Save';
  String get edit => locale.languageCode == 'ar' ? 'تعديل' : 'Edit';
  String get delete => locale.languageCode == 'ar' ? 'حذف' : 'Delete';
  String get yes => locale.languageCode == 'ar' ? 'نعم' : 'Yes';
  String get no => locale.languageCode == 'ar' ? 'لا' : 'No';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations._instance = AppLocalizations(locale);
    return AppLocalizations._instance!;
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}
