import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/utils/currency_formatter.dart';
import 'package:fundora/utils/india_locale.dart';

void main() {
  test('formatInr formats Indian numbering system with rupee symbol and signs', () {
    expect(formatInr(0), '₹0');
    expect(formatInr(500), '₹500');
    expect(formatInr(12500), '₹12,500');
    expect(formatInr(148500), '₹1,48,500');
    expect(formatInr(1250000), '₹12,50,000');
    expect(formatInr(5000, showSign: true), '+₹5,000');
    expect(formatInr(-8500, showSign: true), '-₹8,500');
  });

  test('IndiaLocaleConfig and helpers format DD-MM-YYYY, IST, and +91 mobile', () {
    expect(IndiaLocaleConfig.currencyCode, 'INR');
    expect(IndiaLocaleConfig.dialCode, '+91');
    expect(IndiaLocaleConfig.timeZone, 'Asia/Kolkata');

    final utc = DateTime.utc(2026, 12, 31, 9, 53);
    expect(formatDdMmYyyy(utc), '31-12-2026');
    expect(formatIstTimestamp(utc), '31-12-2026 · 15:23 IST');
    expect(formatIndianMobile('9876543210'), '+91 98765 43210');
    expect(formatIndianMobile('+919876543210'), '+91 98765 43210');
  });
}
