/// India regional configuration and formatting utilities for Fundora.
abstract final class IndiaLocaleConfig {
  static const String country = 'India';
  static const String currencyCode = 'INR';
  static const String currencySymbol = '₹';
  static const String dialCode = '+91';
  static const String dateFormatPattern = 'DD-MM-YYYY';
  static const String timeZone = 'Asia/Kolkata';
  static const String timeZoneAbbr = 'IST (UTC+05:30)';
}

/// Converts [dateTime] to Asia/Kolkata (UTC+05:30) regardless of host TZ.
DateTime toAsiaKolkata(DateTime dateTime) {
  return dateTime.toUtc().add(const Duration(hours: 5, minutes: 30));
}

/// Formats a date in India's standard DD-MM-YYYY format (e.g. 31-12-2026).
String formatDdMmYyyy(DateTime dateTime) {
  final ist = toAsiaKolkata(dateTime);
  final dd = ist.day.toString().padLeft(2, '0');
  final mm = ist.month.toString().padLeft(2, '0');
  final yyyy = ist.year.toString().padLeft(4, '0');
  return '$dd-$mm-$yyyy';
}

/// Formats a timestamp in Asia/Kolkata (IST) with DD-MM-YYYY date.
String formatIstTimestamp(DateTime dateTime) {
  final ist = toAsiaKolkata(dateTime);
  final datePart = formatDdMmYyyy(dateTime);
  final hh = ist.hour.toString().padLeft(2, '0');
  final min = ist.minute.toString().padLeft(2, '0');
  return '$datePart · $hh:$min IST';
}

/// Normalizes a 10-digit Indian mobile number to +91 XXXXX XXXXX.
String formatIndianMobile(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final tenDigits = digits.length >= 10
      ? digits.substring(digits.length - 10)
      : digits;
  if (tenDigits.length != 10) return '${IndiaLocaleConfig.dialCode} $raw';
  return '${IndiaLocaleConfig.dialCode} ${tenDigits.substring(0, 5)} ${tenDigits.substring(5)}';
}
