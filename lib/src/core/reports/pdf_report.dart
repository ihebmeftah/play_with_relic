import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../entities/report.dart';

/// TrueType fonts embedded in the PDF (the built-in PDF ones only cover
/// Western European letters).
typedef PdfFonts = ({Uint8List regular, Uint8List bold, Uint8List arabic});

const _brand = PdfColor.fromInt(0xFF4F46E5);
const _muted = PdfColor.fromInt(0xFF71717A);
const _border = PdfColor.fromInt(0xFFD4D4D8);
const _stripe = PdfColor.fromInt(0xFFF4F4F8);

/// A row can't be split over two pages, so a very long cell is cut.
const _maxCell = 300;

/// A PDF on landscape A4 pages: title, summary, table with its header
/// repeated on each page, page numbers.
Future<Uint8List> renderPdf(Report r, PdfFonts fonts) {
  final regular = pw.Font.ttf(ByteData.sublistView(fonts.regular));
  final bold = pw.Font.ttf(ByteData.sublistView(fonts.bold));
  final arabic = pw.Font.ttf(ByteData.sublistView(fonts.arabic));
  final doc = pw.Document(
    title: r.type.title,
    creator: 'Taskflow',
    theme: pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      fontFallback: [arabic],
    ),
  );

  pw.Widget text(String s, pw.TextStyle style, {bool right = false}) {
    final rtl = _arabic.hasMatch(s);
    return pw.Text(
      s,
      style: style,
      textAlign: right || rtl ? pw.TextAlign.right : pw.TextAlign.left,
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    );
  }

  pw.Widget cell(String s, pw.TextStyle style, {required bool right}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: text(
          s.length > _maxCell ? '${s.substring(0, _maxCell)}...' : s,
          style,
          right: right,
        ),
      );

  final head = pw.TextStyle(
    fontSize: 8.5,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.white,
  );
  const body = pw.TextStyle(fontSize: 8.5);

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(32),
      maxPages: 100000,
      footer: (c) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(top: 8),
        child: pw.Text(
          'Page ${c.pageNumber} of ${c.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
      ),
      build: (_) => [
        pw.Text(
          r.type.title,
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        text(r.subtitle, const pw.TextStyle(fontSize: 10, color: _muted)),
        pw.Text(
          'Generated ${r.generatedAt}',
          style: const pw.TextStyle(fontSize: 9, color: _muted),
        ),
        pw.SizedBox(height: 12),
        pw.Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in r.summary)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border, width: 0.6),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      s.label,
                      style: const pw.TextStyle(fontSize: 8, color: _muted),
                    ),
                    pw.Text(
                      s.value,
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Table(
          border: pw.TableBorder.all(color: _border, width: 0.5),
          columnWidths: {
            for (final (i, c) in r.columns.indexed)
              i: pw.FlexColumnWidth(c.flex.toDouble()),
          },
          children: [
            pw.TableRow(
              repeat: true,
              decoration: const pw.BoxDecoration(color: _brand),
              children: [
                for (final c in r.columns)
                  cell(c.label, head, right: c.numeric),
              ],
            ),
            for (final (i, row) in r.rows.indexed)
              pw.TableRow(
                decoration: i.isOdd
                    ? const pw.BoxDecoration(color: _stripe)
                    : null,
                children: [
                  for (final (j, value) in row.indexed)
                    cell(value, body, right: r.columns[j].numeric),
                ],
              ),
          ],
        ),
        if (r.rows.isEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 12),
            child: pw.Text('Nothing to report.', style: body),
          ),
      ],
    ),
  );
  return doc.save();
}

final _arabic = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');
