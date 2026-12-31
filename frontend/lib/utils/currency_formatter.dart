/// Formats numbers using the Indian numbering system (e.g. ₹1,48,500).
String formatInr(num amount, {bool showSign = false}) {
  final isNegative = amount < 0;
  final absValue = amount.abs().round();
  final digits = absValue.toString();

  String formatted;
  if (digits.length <= 3) {
    formatted = digits;
  } else {
    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < remaining.length; i++) {
      buffer.write(remaining[i]);
      final distFromRight = remaining.length - 1 - i;
      if (distFromRight > 0 && distFromRight % 2 == 0) {
        buffer.write(',');
      }
    }
    formatted = '$buffer,$lastThree';
  }

  if (isNegative) return '-₹$formatted';
  if (showSign && amount > 0) return '+₹$formatted';
  return '₹$formatted';
}
