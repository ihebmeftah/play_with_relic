import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../entities/report.dart';

const _xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
const _main = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';

/// A Word document (Office Open XML): title, summary and one table on
/// landscape A4 pages, its header row repeated on each.
Uint8List renderDocx(Report report) {
  final zip = Archive()
    ..addFile(
      _file(
        '[Content_Types].xml',
        '$_xml<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
            '</Types>',
      ),
    )
    ..addFile(
      _file(
        '_rels/.rels',
        '$_xml<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
            '</Relationships>',
      ),
    )
    ..addFile(_file('word/document.xml', _document(report)));
  return ZipEncoder().encodeBytes(zip);
}

ArchiveFile _file(String name, String text) =>
    ArchiveFile.bytes(name, utf8.encode(text));

String _document(Report r) {
  // Landscape A4 minus margins, in twentieths of a point.
  const width = 16838 - 2 * 720;
  final flex = r.columns.fold(0, (sum, c) => sum + c.flex);
  final widths = [for (final c in r.columns) width * c.flex ~/ flex];

  String row(List<String> cells, {bool header = false, bool shaded = false}) =>
      '<w:tr><w:trPr><w:cantSplit/>${header ? '<w:tblHeader/>' : ''}</w:trPr>'
      '${[for (var i = 0; i < cells.length; i++) '<w:tc><w:tcPr><w:tcW w:w="${widths[i]}" w:type="dxa"/>'
            '${header
                ? '<w:shd w:val="clear" w:color="auto" w:fill="4F46E5"/>'
                : shaded
                ? '<w:shd w:val="clear" w:color="auto" w:fill="F4F4F8"/>'
                : ''}</w:tcPr>'
            '${_paragraph(cells[i], size: 17, bold: header, color: header ? 'FFFFFF' : null, right: r.columns[i].numeric)}'
            '</w:tc>'].join()}</w:tr>';

  const line = 'w:val="single" w:sz="4" w:space="0" w:color="D4D4D8"';
  return '$_xml<w:document xmlns:w="$_main"><w:body>'
      '${_paragraph(r.type.title, size: 36, bold: true)}'
      '${_paragraph(r.subtitle, size: 20, color: '71717A')}'
      '${_paragraph('Generated ${r.generatedAt}', size: 18, color: '71717A')}'
      '${_paragraph([for (final s in r.summary) '${s.label}: ${s.value}'].join('   |   '), size: 20, bold: true, after: 200)}'
      '<w:tbl><w:tblPr><w:tblW w:w="$width" w:type="dxa"/><w:tblBorders>'
      '<w:top $line/><w:left $line/><w:bottom $line/><w:right $line/>'
      '<w:insideH $line/><w:insideV $line/></w:tblBorders>'
      '<w:tblLayout w:type="fixed"/><w:tblCellMar>'
      '<w:left w:w="80" w:type="dxa"/><w:right w:w="80" w:type="dxa"/>'
      '</w:tblCellMar></w:tblPr>'
      '<w:tblGrid>${[for (final w in widths) '<w:gridCol w:w="$w"/>'].join()}</w:tblGrid>'
      '${row([for (final c in r.columns) c.label], header: true)}'
      '${[for (var i = 0; i < r.rows.length; i++) row(r.rows[i], shaded: i.isOdd)].join()}'
      '</w:tbl>'
      '${_paragraph(r.rows.isEmpty ? 'Nothing to report.' : '', size: 20)}'
      '<w:sectPr><w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>'
      '<w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720" w:header="360" w:footer="360" w:gutter="0"/>'
      '</w:sectPr></w:body></w:document>';
}

/// [size] is in half-points.
String _paragraph(
  String text, {
  required int size,
  bool bold = false,
  String? color,
  bool right = false,
  int after = 40,
}) =>
    '<w:p><w:pPr><w:spacing w:before="40" w:after="$after"/>'
    '${right ? '<w:jc w:val="right"/>' : ''}</w:pPr>'
    '<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
    '${bold ? '<w:b/>' : ''}${color == null ? '' : '<w:color w:val="$color"/>'}'
    '<w:sz w:val="$size"/><w:szCs w:val="$size"/></w:rPr>'
    '<w:t xml:space="preserve">${_escape(text)}</w:t></w:r></w:p>';

/// XML text. Control characters are not allowed in XML at all, even
/// escaped, and would make Word refuse the file.
String _escape(String s) => s
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
