// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportFigureDto _$ReportFigureDtoFromJson(Map<String, dynamic> json) =>
    _ReportFigureDto(
      label: json['label'] as String,
      value: json['value'] as String,
    );

Map<String, dynamic> _$ReportFigureDtoToJson(_ReportFigureDto instance) =>
    <String, dynamic>{'label': instance.label, 'value': instance.value};

_ReportColumnDto _$ReportColumnDtoFromJson(Map<String, dynamic> json) =>
    _ReportColumnDto(
      label: json['label'] as String,
      flex: (json['flex'] as num).toInt(),
      numeric: json['numeric'] as bool,
    );

Map<String, dynamic> _$ReportColumnDtoToJson(_ReportColumnDto instance) =>
    <String, dynamic>{
      'label': instance.label,
      'flex': instance.flex,
      'numeric': instance.numeric,
    };

_ReportResponseDto _$ReportResponseDtoFromJson(Map<String, dynamic> json) =>
    _ReportResponseDto(
      type: $enumDecode(_$ReportTypeEnumMap, json['type']),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      generatedAt: json['generatedAt'] as String,
      summary: (json['summary'] as List<dynamic>)
          .map((e) => ReportFigureDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      columns: (json['columns'] as List<dynamic>)
          .map((e) => ReportColumnDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      rows: (json['rows'] as List<dynamic>)
          .map((e) => (e as List<dynamic>).map((e) => e as String).toList())
          .toList(),
    );

Map<String, dynamic> _$ReportResponseDtoToJson(_ReportResponseDto instance) =>
    <String, dynamic>{
      'type': _$ReportTypeEnumMap[instance.type]!,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'generatedAt': instance.generatedAt,
      'summary': instance.summary.map((e) => e.toJson()).toList(),
      'columns': instance.columns.map((e) => e.toJson()).toList(),
      'rows': instance.rows,
    };

const _$ReportTypeEnumMap = {
  ReportType.tasks: 'tasks',
  ReportType.projects: 'projects',
  ReportType.team: 'team',
  ReportType.meetings: 'meetings',
};
