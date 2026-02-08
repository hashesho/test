/// Input validation service for form validation and user input checking
class ValidationService {
  // Email validation
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null; // Valid
  }

  // Password validation
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    // Check for at least one uppercase letter
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one number
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    // Check for at least one special character
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }

    return null; // Valid
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }

    return null; // Valid
  }

  // Phone number validation
  static String? validatePhoneNumber(String? phone) {
    if (phone == null || phone.isEmpty) {
      return null; // Phone is optional
    }

    final phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
    if (!phoneRegex.hasMatch(phone.replaceAll(RegExp(r'[^\d+]'), ''))) {
      return 'Please enter a valid phone number';
    }

    return null; // Valid
  }

  // Name validation
  static String? validateName(String? name, {String fieldName = 'Name'}) {
    if (name == null || name.isEmpty) {
      return '$fieldName is required';
    }

    if (name.length < 2) {
      return '$fieldName must be at least 2 characters long';
    }

    if (name.length > 50) {
      return '$fieldName must be less than 50 characters';
    }

    final nameRegex = RegExp(r'^[a-zA-Z\s\-\'’]+$');
    if (!nameRegex.hasMatch(name)) {
      return '$fieldName can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null; // Valid
  }

  // Restaurant name validation
  static String? validateRestaurantName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Restaurant name is required';
    }

    if (name.length < 2) {
      return 'Restaurant name must be at least 2 characters long';
    }

    if (name.length > 100) {
      return 'Restaurant name must be less than 100 characters';
    }

    return null; // Valid
  }

  // Menu item name validation
  static String? validateMenuItemName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Menu item name is required';
    }

    if (name.length < 1) {
      return 'Menu item name cannot be empty';
    }

    if (name.length > 100) {
      return 'Menu item name must be less than 100 characters';
    }

    return null; // Valid
  }

  // Price validation
  static String? validatePrice(String? priceString) {
    if (priceString == null || priceString.isEmpty) {
      return 'Price is required';
    }

    final price = double.tryParse(priceString);
    if (price == null) {
      return 'Please enter a valid price';
    }

    if (price < 0) {
      return 'Price cannot be negative';
    }

    if (price > 999999.99) {
      return 'Price cannot exceed 999,999.99';
    }

    return null; // Valid
  }

  // Rating validation
  static String? validateRating(double? rating) {
    if (rating == null) {
      return 'Rating is required';
    }

    if (rating < 1.0 || rating > 5.0) {
      return 'Rating must be between 1.0 and 5.0';
    }

    return null; // Valid
  }

  // Address validation
  static String? validateAddress(String? address) {
    if (address == null || address.isEmpty) {
      return 'Address is required';
    }

    if (address.length < 10) {
      return 'Address must be at least 10 characters long';
    }

    if (address.length > 500) {
      return 'Address must be less than 500 characters';
    }

    return null; // Valid
  }

  // Postal code validation (basic)
  static String? validatePostalCode(String? postalCode) {
    if (postalCode == null || postalCode.isEmpty) {
      return 'Postal code is required';
    }

    if (postalCode.length < 3 || postalCode.length > 10) {
      return 'Postal code must be between 3 and 10 characters';
    }

    return null; // Valid
  }

  // URL validation
  static String? validateUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null; // URL is optional
    }

    final urlRegex = RegExp(r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$');
    if (!urlRegex.hasMatch(url)) {
      return 'Please enter a valid URL';
    }

    return null; // Valid
  }

  // Review/comment validation
  static String? validateReview(String? review) {
    if (review == null || review.isEmpty) {
      return 'Review cannot be empty';
    }

    if (review.length < 10) {
      return 'Review must be at least 10 characters long';
    }

    if (review.length > 1000) {
      return 'Review must be less than 1000 characters';
    }

    return null; // Valid
  }

  // Quantity validation
  static String? validateQuantity(int? quantity) {
    if (quantity == null) {
      return 'Quantity is required';
    }

    if (quantity < 1) {
      return 'Quantity must be at least 1';
    }

    if (quantity > 99) {
      return 'Quantity cannot exceed 99';
    }

    return null; // Valid
  }

  // Combined form validation
  static Map<String, String?> validateSignUpForm({
    required String email,
    required String password,
    required String confirmPassword,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    return {
      'email': validateEmail(email),
      'password': validatePassword(password),
      'confirmPassword': validateConfirmPassword(password, confirmPassword),
      'firstName': validateName(firstName, fieldName: 'First name'),
      'lastName': validateName(lastName, fieldName: 'Last name'),
      'phone': validatePhoneNumber(phone),
    };
  }

  static Map<String, String?> validateSignInForm({
    required String email,
    required String password,
  }) {
    return {
      'email': validateEmail(email),
      'password': validatePassword(password),
    };
  }

  static Map<String, String?> validateRestaurantForm({
    required String name,
    required String description,
    String? phone,
    String? website,
    required String address,
    String? postalCode,
  }) {
    return {
      'name': validateRestaurantName(name),
      'description': validateReview(description), // Reuse review validation for description
      'phone': validatePhoneNumber(phone),
      'website': validateUrl(website),
      'address': validateAddress(address),
      'postalCode': validatePostalCode(postalCode),
    };
  }

  static Map<String, String?> validateMenuItemForm({
    required String name,
    required String description,
    required String price,
    String? imageUrl,
  }) {
    return {
      'name': validateMenuItemName(name),
      'description': validateReview(description),
      'price': validatePrice(price),
      'imageUrl': validateUrl(imageUrl),
    };
  }

  // Check if form is valid (no validation errors)
  static bool isFormValid(Map<String, String?> validationResults) {
    return validationResults.values.every((error) => error == null);
  }

  // Get all validation errors as a single string
  static String getFormErrors(Map<String, String?> validationResults) {
    final errors = validationResults.values.where((error) => error != null).toList();
    return errors.join('\n');
  }
}
