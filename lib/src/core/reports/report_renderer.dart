import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../../entities/report.dart';
import 'csv_report.dart';
import 'docx_report.dart';
import 'pdf_report.dart';

/// Turns a [Report] into a file. Runs in a separate isolate: a long PDF
/// must not hold up other requests.
class ReportRenderer {
  ReportRenderer({this._fontsDir = 'assets/fonts'});

  /// Relative to the directory the server starts in, like `.env`.
  final String _fontsDir;
  Future<PdfFonts>? _fonts;

  Future<Uint8List> render(Report report, ReportFormat format) async {
    switch (format) {
      case ReportFormat.csv:
        return Isolate.run(() => renderCsv(report));
      case ReportFormat.docx:
        return Isolate.run(() => renderDocx(report));
      case ReportFormat.pdf:
        final fonts = await (_fonts ??= _loadFonts());
        return Isolate.run(() => renderPdf(report, fonts));
    }
  }

  Future<PdfFonts> _loadFonts() async {
    Future<Uint8List> read(String name) =>
        File('$_fontsDir/$name.ttf').readAsBytes();
    try {
      return (
        regular: await read('Roboto-Regular'),
        bold: await read('Roboto-Bold'),
        arabic: await read('NotoSansArabic-Regular'),
      );
    } catch (_) {
      _fonts = null; // try again next time
      rethrow;
    }
  }
}
