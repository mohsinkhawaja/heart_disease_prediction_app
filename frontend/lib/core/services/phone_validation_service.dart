class PhoneValidationService {
  static String? validatePhoneInput(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters for validation
    String digitsOnly = value.replaceAll(RegExp(r'[^\d+]'), '');

    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    if (digitsOnly.length > 15) {
      return 'Phone number cannot exceed 15 digits';
    }

    if (!RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(value)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  static bool isValidPhoneFormat(String phoneNumber) {
    // Basic validation for international format
    if (phoneNumber.startsWith('+')) {
      String digits = phoneNumber.substring(1).replaceAll(RegExp(r'[^\d]'), '');
      return digits.length >= 10 && digits.length <= 15;
    }

    // Local format validation
    String digits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  static String formatPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    if (cleaned.startsWith('+')) {
      return cleaned;
    } else if (cleaned.length >= 10) {
      // For US numbers, format as +1XXXXXXXXXX
      if (cleaned.length == 10) {
        return '+1$cleaned';
      }
      return '+$cleaned';
    }

    return phoneNumber;
  }

  static String getCountryCodeFromNumber(String phoneNumber) {
    if (phoneNumber.startsWith('+1')) return 'US';
    if (phoneNumber.startsWith('+44')) return 'GB';
    if (phoneNumber.startsWith('+91')) return 'IN';
    if (phoneNumber.startsWith('+49')) return 'DE';
    if (phoneNumber.startsWith('+33')) return 'FR';
    if (phoneNumber.startsWith('+81')) return 'JP';
    if (phoneNumber.startsWith('+86')) return 'CN';
    if (phoneNumber.startsWith('+92')) return 'PK';
    // Add more country codes as needed
    return 'US'; // Default
  }
}
