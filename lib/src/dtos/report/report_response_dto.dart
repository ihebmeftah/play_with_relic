import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/report.dart';

part 'report_response_dto.freezed.dart';
part 'report_response_dto.g.dart';

@freezed
abstract class ReportFigureDto with _$ReportFigureDto {
  const factory ReportFigureDto({
    required String label,
    required String value,
  }) = _ReportFigureDto;

  factory ReportFigureDto.fromJson(Map<String, dynamic> json) =>
      _$ReportFigureDtoFromJson(json);
}

@freezed
abstract class ReportColumnDto with _$ReportColumnDto {
  const factory ReportColumnDto({
    required String label,
    required int flex,
    required bool numeric,
  }) = _ReportColumnDto;

  factory ReportColumnDto.fromJson(Map<String, dynamic> json) =>
      _$ReportColumnDtoFromJson(json);
}

/// Output DTO of `GET /api/v1/reports/:type` (the on-screen preview): the
/// same content as the files.
@freezed
abstract class ReportResponseDto with _$ReportResponseDto {
  // ignore: invalid_annotation_target
  @JsonSerializable(explicitToJson: true)
  const factory ReportResponseDto({
    required ReportType type,
    required String title,
    required String subtitle,
    required String generatedAt,
    required List<ReportFigureDto> summary,
    required List<ReportColumnDto> columns,
    required List<List<String>> rows,
  }) = _ReportResponseDto;

  factory ReportResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReportResponseDtoFromJson(json);

  factory ReportResponseDto.fromReport(Report r) => ReportResponseDto(
    type: r.type,
    title: r.type.title,
    subtitle: r.subtitle,
    generatedAt: r.generatedAt,
    summary: [
      for (final s in r.summary)
        ReportFigureDto(label: s.label, value: s.value),
    ],
    columns: [
      for (final c in r.columns)
        ReportColumnDto(label: c.label, flex: c.flex, numeric: c.numeric),
    ],
    rows: r.rows,
  );
}
