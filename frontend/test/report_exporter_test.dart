import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/utils/report_exporter.dart';

void main() {
  test('buildCsvReport escapes commas and quotes per RFC 4180', () {
    final csv = buildCsvReport(
      title: 'Fundora, Report',
      headers: const ['Member', 'Amount'],
      rows: const [
        ['Asha "Admin" Rao', '₹5,000'],
      ],
    );

    expect(csv, contains('"Fundora, Report"'));
    expect(csv, contains('"Asha ""Admin"" Rao"'));
    expect(csv, contains('"₹5,000"'));
  });

  test('buildPdfReport generates valid PDF 1.4 header, xref, and EOF', () {
    final bytes = buildPdfReport(
      title: 'Fundora Monthly Report',
      subtitle: 'Period: December 2026',
      headers: const ['Date', 'Item', 'Amount'],
      rows: const [
        ['31-12-2026', 'Contribution', '₹5,000'],
      ],
      summaryPairs: const [('Total', '₹5,000')],
    );

    final text = String.fromCharCodes(bytes);
    expect(text.startsWith('%PDF-1.4\n'), isTrue);
    expect(text, contains('xref'));
    expect(text.trimRight().endsWith('%%EOF'), isTrue);
    expect(text, contains('INR 5,000'));
  });
}
