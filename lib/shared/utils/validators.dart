/// Validation utility functions matching the React mockup's validation logic.
class Validators {
  Validators._();

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required.';
    final regex = RegExp(r'\S+@\S+\.\S+');
    if (!regex.hasMatch(value)) return 'Email format is invalid.';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password.';
    if (value != password) return 'Passwords do not match.';
    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) return 'Full Name is required.';
    return null;
  }

  /// Phone: 10-12 digits (Egyptian standard)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone Number is required.';
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 12) {
      return 'Phone Number must contain 10-12 digits.';
    }
    return null;
  }

  /// SSN: Egyptian National ID — exactly 14 digits
  static String? validateSSN(String? value) {
    if (value == null || value.isEmpty) return 'National ID is required.';
    if (!RegExp(r'^\d{14}$').hasMatch(value)) {
      return 'National ID must be 14 digits.';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? validateBudget(String? value) {
    if (value == null || value.isEmpty) return 'A valid budget is required.';
    final parsed = double.tryParse(value);
    if (parsed == null || parsed <= 0) return 'A valid budget is required.';
    return null;
  }
}
