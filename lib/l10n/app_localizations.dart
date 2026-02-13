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

  // Address Related
  String get addNewAddress => locale.languageCode == 'ar' ? 'إضافة عنوان جديد' : 'Add New Address';
  String get noAddressesYet => locale.languageCode == 'ar' ? 'لا توجد عناوين بعد' : 'No Addresses Yet';
  String get addFirstAddressToContinue => locale.languageCode == 'ar' ? 'أضف عنوانك الأول للمتابعة' : 'Add your first address to continue';
  String get addressDetails => locale.languageCode == 'ar' ? 'تفاصيل العنوان' : 'Address Details';
  String get addressNickname => locale.languageCode == 'ar' ? 'لقب العنوان' : 'Address Nickname';
  String get addressNicknameHint => locale.languageCode == 'ar' ? 'مثال: المنزل، العمل، بيت الأم' : 'e.g., Home, Work, Mom\'s House';
  String get city => locale.languageCode == 'ar' ? 'المدينة' : 'City';
  String get cityHint => locale.languageCode == 'ar' ? 'مثال: نيويورك، لوس أنجلوس' : 'e.g., New York, Los Angeles';
  String get neighborhood => locale.languageCode == 'ar' ? 'الحي' : 'Neighborhood';
  String get neighborhoodHint => locale.languageCode == 'ar' ? 'مثال: مانهاتن، بروكلين' : 'e.g., Manhattan, Brooklyn';
  String get streetAddress => locale.languageCode == 'ar' ? 'عنوان الشارع' : 'Street Address';
  String get streetAddressHint => locale.languageCode == 'ar' ? 'مثال: 123 شارع الرئيسي، شقة 4ب' : 'e.g., 123 Main Street, Apt 4B';
  String get notesOptional => locale.languageCode == 'ar' ? 'ملاحظات (اختياري)' : 'Notes (Optional)';
  String get notesHint => locale.languageCode == 'ar' ? 'مثال: بالقرب من الحديقة، اسم المبنى، رقم الطابق' : 'e.g., Near the park, Building name, Floor number';
  String get setAsDefaultAddress => locale.languageCode == 'ar' ? 'تعيين كعنوان افتراضي' : 'Set as default address';
  String get updateAddress => locale.languageCode == 'ar' ? 'تحديث العنوان' : 'Update Address';
  String get addAddress => locale.languageCode == 'ar' ? 'إضافة عنوان' : 'Add Address';
  String get addressUpdatedSuccessfully => locale.languageCode == 'ar' ? 'تم تحديث العنوان بنجاح!' : 'Address updated successfully!';
  String get addressAddedSuccessfully => locale.languageCode == 'ar' ? 'تم إضافة العنوان بنجاح!' : 'Address added successfully!';
  String get recommendedRestaurants => locale.languageCode == 'ar' ? 'المطاعم الشائعة' : 'Popular Restaurants';
  String get deliveryAddresses => locale.languageCode == 'ar' ? 'عناوين التوصيل' : 'Delivery Addresses';
  
  // Order History
  String get orderHistory => locale.languageCode == 'ar' ? 'سجل الطلبات' : 'Order History';
  String get orderDetails => locale.languageCode == 'ar' ? 'تفاصيل الطلب' : 'Order Details';
  String get active => locale.languageCode == 'ar' ? 'نشط' : 'Active';
  String get completed => locale.languageCode == 'ar' ? 'مكتمل' : 'Completed';
  String get all => locale.languageCode == 'ar' ? 'الكل' : 'All';
  String get noOrders => locale.languageCode == 'ar' ? 'لا توجد طلبات' : 'No orders found';
  String get noOrdersSubtitle => locale.languageCode == 'ar' ? 'لم تقم بوضع أي طلبات بعد' : 'You haven\'t placed any orders yet';
  String get item => locale.languageCode == 'ar' ? 'صنف' : 'item';
  String get items => locale.languageCode == 'ar' ? 'أصناف' : 'items';
  String get retry => locale.languageCode == 'ar' ? 'إعادة المحاولة' : 'Retry';
  String get selectDeliveryAddress => locale.languageCode == 'ar' ? 'اختر عنوان التوصيل' : 'Select Delivery Address';
  String get addFirstAddress => locale.languageCode == 'ar' ? 'أضف عنوانك الأول' : 'Add First Address';
  String get deleteAddressConfirmation => locale.languageCode == 'ar' ? 'هل أنت متأكد من أنك تريد حذف هذا العنوان؟' : 'Are you sure you want to delete this address?';

  // Authentication
  String get welcomeToStackFood => locale.languageCode == 'ar' ? 'مرحباً بك في StackFood!' : 'Welcome to StackFood!';
  String get signInOrCreateAccount => locale.languageCode == 'ar' ? 'سجل الدخول أو أنشئ حساباً للاستمتاع بالعروض الحصرية والدفع الأسرع.' : 'Sign in or create an account to enjoy exclusive offers and faster checkout.';
  String get signIn => locale.languageCode == 'ar' ? 'تسجيل الدخول' : 'Sign In';
  String get createAccount => locale.languageCode == 'ar' ? 'إنشاء حساب' : 'Create Account';
  String get skipForNow => locale.languageCode == 'ar' ? 'تخطي لوقت الحالي' : 'Skip for now';
  String get signInToContinue => locale.languageCode == 'ar' ? 'سجل الدخول لمتابعة حسابك' : 'Sign in to continue to your account';
  String get email => locale.languageCode == 'ar' ? 'البريد الإلكتروني' : 'Email';
  String get password => locale.languageCode == 'ar' ? 'كلمة المرور' : 'Password';
  String get forgotPassword => locale.languageCode == 'ar' ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  String get dontHaveAccount => locale.languageCode == 'ar' ? 'ليس لديك حساب؟' : "Don't have an account?";
  String get createAccountNow => locale.languageCode == 'ar' ? 'إنشاء حساب الآن' : 'Create account now';
  String get googleSignIn => locale.languageCode == 'ar' ? 'تسجيل الدخول بحساب جوجل' : 'Sign in with Google';
  String get facebookSignIn => locale.languageCode == 'ar' ? 'تسجيل الدخول بحساب فيسبوك' : 'Sign in with Facebook';
  String get signOut => locale.languageCode == 'ar' ? 'تسجيل الخروج' : 'Sign Out';
  String get signOutConfirmation => locale.languageCode == 'ar' ? 'هل أنت متأكد أنك تريد تسجيل الخروج؟' : 'Are you sure you want to sign out?';
  String get cancel => locale.languageCode == 'ar' ? 'إلغاء' : 'Cancel';

  // Categories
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
  String get myPortfolio => locale.languageCode == 'ar' ? 'ملفي الشخصي' : 'My Portfolio';
  String get achievements => locale.languageCode == 'ar' ? 'الإنجازات' : 'Achievements';
  String get activity => locale.languageCode == 'ar' ? 'النشاط' : 'Activity';
  String get bookmarks => locale.languageCode == 'ar' ? 'الإشارات المرجعية' : 'Bookmarks';
  String get addressBook => locale.languageCode == 'ar' ? 'دفتر العناوين' : 'Address Book';
  String get likes => locale.languageCode == 'ar' ? 'الإعجابات' : 'Likes';
  String get menuItems => locale.languageCode == 'ar' ? 'عناصر القائمة' : 'Menu Items';
  String get settings => locale.languageCode == 'ar' ? 'الإعدادات' : 'Settings';
  String get notifications => locale.languageCode == 'ar' ? 'الإشعارات' : 'Notifications';
  String get privacy => locale.languageCode == 'ar' ? 'الخصوصية' : 'Privacy';
  String get helpSupport => locale.languageCode == 'ar' ? 'المساعدة والدعم' : 'Help & Support';
  String get about => locale.languageCode == 'ar' ? 'حول' : 'About';

  // Social Media Platforms
  String get facebook => locale.languageCode == 'ar' ? 'فيسبوك' : 'Facebook';
  String get instagram => locale.languageCode == 'ar' ? 'انستغرام' : 'Instagram';

  // Actions
  String get call => locale.languageCode == 'ar' ? 'اتصال' : 'Call';

  // Language Names
  String get english => locale.languageCode == 'ar' ? 'English' : 'English';
  String get arabic => locale.languageCode == 'ar' ? 'العربية' : 'العربية';

  // Theme Toggle
  String get switchToLightMode => locale.languageCode == 'ar' ? 'التبديل إلى الوضع الفاتح' : 'Switch to Light Mode';
  String get switchToDarkMode => locale.languageCode == 'ar' ? 'التبديل إلى الوضع الداكن' : 'Switch to Dark Mode';

  // Bottom Navigation
  String get home => locale.languageCode == 'ar' ? 'الرئيسية' : 'Home';
  String get explore => locale.languageCode == 'ar' ? 'استكشف' : 'Explore';
  String get person => locale.languageCode == 'ar' ? 'شخصي' : 'Profile';

  // Common
  String get loading => locale.languageCode == 'ar' ? 'جاري التحميل...' : 'Loading...';
  String get error => locale.languageCode == 'ar' ? 'خطأ' : 'Error';
  String get confirm => locale.languageCode == 'ar' ? 'تأكيد' : 'Confirm';
  String get save => locale.languageCode == 'ar' ? 'حفظ' : 'Save';
  String get edit => locale.languageCode == 'ar' ? 'تعديل' : 'Edit';
  String get delete => locale.languageCode == 'ar' ? 'حذف' : 'Delete';
  String get yes => locale.languageCode == 'ar' ? 'نعم' : 'Yes';
  String get no => locale.languageCode == 'ar' ? 'لا' : 'No';
  String get dismiss => locale.languageCode == 'ar' ? 'إغلاق' : 'Dismiss';

  // Error Messages
  String get networkError => locale.languageCode == 'ar' ? 'فشل الاتصال بالإنترنت. يرجى التحقق من اتصالك والمحاولة مرة أخرى.' : 'Network connection failed. Please check your internet connection and try again.';
  String get timeoutError => locale.languageCode == 'ar' ? 'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.' : 'Request timed out. Please try again.';
  String get dataFormatError => locale.languageCode == 'ar' ? 'خطأ في تنسيق البيانات. يرجى المحاولة مرة أخرى.' : 'Data format error. Please try again.';
  String get connectionError => locale.languageCode == 'ar' ? 'فشل الاتصال بالخادم. يرجى المحاولة مرة أخرى لاحقاً.' : 'Failed to connect to server. Please try again later.';
  String get notFoundError => locale.languageCode == 'ar' ? 'الصفحة المطلوبة غير موجودة.' : 'The requested page was not found.';
  String get unauthorizedError => locale.languageCode == 'ar' ? 'ليس لديك صلاحية الوصول. يرجى تسجيل الدخول.' : 'You don\'t have permission to access. Please login.';
  String get serverError => locale.languageCode == 'ar' ? 'حدث خطأ في الخادم. يرجى المحاولة مرة أخرى لاحقاً.' : 'Server error occurred. Please try again later.';
  String get genericError => locale.languageCode == 'ar' ? 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.' : 'An unexpected error occurred. Please try again.';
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
