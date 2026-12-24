/// What a report lists.
enum ReportType {
  tasks('Tasks report'),
  projects('Projects report'),
  team('Team workload report'),
  meetings('Meetings report');

  const ReportType(this.title);

  final String title;

  static ReportType? tryParse(String value) =>
      values.where((t) => t.name == value).firstOrNull;
}

/// The files a report can be downloaded as.
enum ReportFormat {
  csv('text/csv'),
  docx(
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  ),
  pdf('application/pdf');

  const ReportFormat(this.contentType);

  final String contentType;

  static ReportFormat? tryParse(String value) =>
      values.where((f) => f.name == value).firstOrNull;
}

/// A column: [flex] is its relative width on a page.
class ReportColumn {
  const ReportColumn(this.label, {this.flex = 2, this.numeric = false});

  final String label;
  final int flex;
  final bool numeric;
}

/// A finished report: plain text cells, ready for any [ReportFormat].
class Report {
  const Report({
    required this.type,
    required this.generatedAt,
    required this.subtitle,
    required this.summary,
    required this.columns,
    required this.rows,
  });

  final ReportType type;

  /// `YYYY-MM-DD HH:MM` in the caller's time zone, with its UTC offset.
  final String generatedAt;

  /// What it covers (period, project, scope).
  final String subtitle;

  /// Headline figures.
  final List<({String label, String value})> summary;
  final List<ReportColumn> columns;
  final List<List<String>> rows;
}
