import 'dart:convert';
import 'dart:typed_data';

import '../../entities/report.dart';

/// RFC 4180 CSV: a header line, then one line per row (no summary, so it
/// loads as a clean table). Starts with a UTF-8 BOM, without which Excel
/// garbles accents.
Uint8List renderCsv(Report report) {
  final lines = [
    [for (final c in report.columns) c.label],
    ...report.rows,
  ].map((row) => row.map(_cell).join(','));
  return Uint8List.fromList([
    0xEF, 0xBB, 0xBF, //
    ...utf8.encode('${lines.join('\r\n')}\r\n'),
  ]);
}

/// Titles and names are typed by users: one starting like a formula is
/// prefixed with an apostrophe, so a spreadsheet shows it instead of
/// running it.
String _cell(String value) {
  final text = value.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$value" : value;
  return text.contains(RegExp('[",\r\n]'))
      ? '"${text.replaceAll('"', '""')}"'
      : text;
}
