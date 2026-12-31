import 'dart:convert';
import 'dart:typed_data';

/// Generates RFC 4180-compliant CSV text from headers and rows.
String buildCsvReport({
  required String title,
  required List<String> headers,
  required List<List<String>> rows,
}) {
  String escapeCell(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  final buffer = StringBuffer();
  buffer.writeln(escapeCell(title));
  buffer.writeln(headers.map(escapeCell).join(','));
  for (final row in rows) {
    buffer.writeln(row.map(escapeCell).join(','));
  }
  return buffer.toString();
}

/// Generates a valid single-page PDF 1.4 document in memory with Helvetica text.
Uint8List buildPdfReport({
  required String title,
  required String subtitle,
  required List<String> headers,
  required List<List<String>> rows,
  required List<(String label, String value)> summaryPairs,
}) {
  String escapePdf(String text) {
    return text
        .replaceAll('₹', 'INR ')
        .replaceAll('\\', '\\\\')
        .replaceAll('(', '\\(')
        .replaceAll(')', '\\)');
  }

  final content = StringBuffer();
  content.writeln('BT');
  content.writeln('/F2 16 Tf');
  content.writeln('48 760 Td');
  content.writeln('(${escapePdf(title)}) Tj');

  content.writeln('/F1 10 Tf');
  content.writeln('0 -18 Td');
  content.writeln('(${escapePdf(subtitle)}) Tj');

  content.writeln('0 -18 Td');
  for (final pair in summaryPairs) {
    content.writeln('(${escapePdf('${pair.$1}: ${pair.$2}')}) Tj');
    content.writeln('0 -14 Td');
  }

  content.writeln('0 -8 Td');
  content.writeln('/F2 10 Tf');
  content.writeln('(${escapePdf(headers.join('  |  '))}) Tj');

  content.writeln('/F1 9 Tf');
  for (final row in rows.take(28)) {
    content.writeln('0 -14 Td');
    content.writeln('(${escapePdf(row.join('  |  '))}) Tj');
  }
  content.writeln('ET');

  final streamStr = content.toString();
  final streamBytes = latin1.encode(streamStr);

  final objects = <String>[
    '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
    '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
    '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >>\nendobj\n',
    '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n',
    '6 0 obj\n<< /Length ${streamBytes.length} >>\nstream\n$streamStr\nendstream\nendobj\n',
  ];

  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(pdf.length);
    pdf.write(obj);
  }

  final xrefOffset = pdf.length;
  pdf.writeln('xref');
  pdf.writeln('0 ${objects.length + 1}');
  pdf.writeln('0000000000 65535 f ');
  for (var i = 1; i < offsets.length; i++) {
    pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer');
  pdf.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
  pdf.writeln('startxref');
  pdf.writeln('$xrefOffset');
  pdf.write('%%EOF');

  return Uint8List.fromList(latin1.encode(pdf.toString()));
}
