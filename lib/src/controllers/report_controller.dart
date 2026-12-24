import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/attachment_response.dart';
import '../core/http/day_query.dart';
import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/reports/report_renderer.dart';
import '../dtos/project/project_schemas.dart';
import '../dtos/report/report_response_dto.dart';
import '../entities/report.dart';
import '../middleware/authenticate.dart';
import '../services/report_service.dart';

/// HTTP layer for reports: a JSON preview, or the same content as a file
/// rendered here.
class ReportController {
  ReportController(this._service, this._renderer);

  final ReportService _service;
  final ReportRenderer _renderer;

  /// GET /api/v1/reports/:type?format=&from=&to=&projectId=&utcOffset=
  Future<Response> show(Request req) async {
    final type =
        ReportType.tryParse(req.rawPathParameters[#type] ?? '') ??
        (throw const NotFoundException('No such report'));
    final query = req.url.queryParameters;
    final rawFormat = query['format'] ?? '';
    final format = ReportFormat.tryParse(rawFormat);
    if (format == null && rawFormat.isNotEmpty && rawFormat != 'json') {
      throw ValidationException({
        'format':
            'Must be one of: json, '
            '${ReportFormat.values.map((f) => f.name).join(', ')}',
      });
    }
    final offset = _utcOffset(query['utcOffset']);
    final report = await _service.build(req.account, type, (
      from: dayQuery(query, 'from'),
      to: dayQuery(query, 'to'),
      projectId: req.queryParameters(projectIdQueryParam),
      utcOffset: offset,
    ));
    if (format == null) {
      return JsonResponse.ok({
        'data': ReportResponseDto.fromReport(report).toJson(),
      });
    }
    final day = formatDay(DateTime.now().toUtc().add(offset));
    return downloadResponse(
      await _renderer.render(report, format),
      contentType: format.contentType,
      fileName: '${type.name}-report-$day.${format.name}',
      cacheControl: 'no-store',
    );
  }

  /// `?utcOffset=60`: the caller's minutes east of UTC (default 0).
  static Duration _utcOffset(String? raw) {
    if (raw == null || raw.isEmpty) return Duration.zero;
    final minutes = int.tryParse(raw);
    if (minutes == null || minutes.abs() > 14 * 60) {
      throw ValidationException({'utcOffset': 'Must be minutes (-840 to 840)'});
    }
    return Duration(minutes: minutes);
  }
}
