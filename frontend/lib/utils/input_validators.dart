/// Centralized input validation helpers for Fundora forms and API payloads.
abstract final class InputValidators {
  static String? validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2 || text.length > 80) {
      return 'Enter a valid full name (2-80 characters)';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validateIndianMobile(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    final ten = digits.length >= 10 && digits.startsWith('91')
        ? digits.substring(digits.length - 10)
        : digits;
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(ten)) {
      return 'Enter a valid 10-digit +91 mobile number';
    }
    return null;
  }

  static String? validateStrongPassword(String? value) {
    final text = value ?? '';
    if (text.length < 6 || text.length > 128) {
      return 'Password must be at least 6 characters';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
    final hasDigit = RegExp(r'\d').hasMatch(text);
    if (!hasLetter || !hasDigit) {
      return 'Password must include both letters and numbers';
    }
    return null;
  }

  static String? validatePositiveAmount(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid positive INR amount';
    }
    return null;
  }
}
