// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportFigure _$ReportFigureFromJson(Map<String, dynamic> json) => ReportFigure(
  label: json['label'] as String,
  value: json['value'] as String,
);

ReportColumn _$ReportColumnFromJson(Map<String, dynamic> json) => ReportColumn(
  label: json['label'] as String,
  flex: (json['flex'] as num?)?.toInt() ?? 2,
  numeric: json['numeric'] as bool? ?? false,
);

Report _$ReportFromJson(Map<String, dynamic> json) => Report(
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  summary: (json['summary'] as List<dynamic>)
      .map((e) => ReportFigure.fromJson(e as Map<String, dynamic>))
      .toList(),
  columns: (json['columns'] as List<dynamic>)
      .map((e) => ReportColumn.fromJson(e as Map<String, dynamic>))
      .toList(),
  rows: (json['rows'] as List<dynamic>)
      .map((e) => (e as List<dynamic>).map((e) => e as String).toList())
      .toList(),
);
