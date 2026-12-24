import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

/// API `:type` of `/api/v1/reports`.
enum ReportType {
  tasks('Tasks'),
  projects('Projects'),
  team('Team'),
  meetings('Meetings');

  const ReportType(this.label);

  final String label;

  static ReportType parse(String? value) =>
      values.firstWhere((t) => t.name == value, orElse: () => tasks);
}

/// Files the server can make.
enum ReportFormat {
  csv('CSV'),
  docx('Word'),
  pdf('PDF');

  const ReportFormat(this.label);

  final String label;
}

/// Which report. Days are local, both included; `null` = no limit.
/// Value-equal so it can key a provider family.
class ReportQuery {
  const ReportQuery({required this.type, this.from, this.to, this.projectId});

  final ReportType type;
  final DateTime? from;
  final DateTime? to;
  final int? projectId;

  @override
  bool operator ==(Object other) =>
      other is ReportQuery &&
      other.type == type &&
      other.from == from &&
      other.to == to &&
      other.projectId == projectId;

  @override
  int get hashCode => Object.hash(type, from, to, projectId);
}

@JsonSerializable(createToJson: false)
class ReportFigure {
  const ReportFigure({required this.label, required this.value});

  factory ReportFigure.fromJson(Map<String, dynamic> json) =>
      _$ReportFigureFromJson(json);

  final String label;
  final String value;
}

@JsonSerializable(createToJson: false)
class ReportColumn {
  const ReportColumn({
    required this.label,
    this.flex = 2,
    this.numeric = false,
  });

  factory ReportColumn.fromJson(Map<String, dynamic> json) =>
      _$ReportColumnFromJson(json);

  final String label;

  /// Relative width.
  final int flex;
  final bool numeric;
}

/// The content of a report, as in its files.
@JsonSerializable(createToJson: false)
class Report {
  const Report({
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.columns,
    required this.rows,
  });

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);

  final String title;
  final String subtitle;
  final List<ReportFigure> summary;
  final List<ReportColumn> columns;
  final List<List<String>> rows;
}
