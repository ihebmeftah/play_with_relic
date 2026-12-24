import 'dart:typed_data';

import '../../../core/network/api_exception.dart';
import '../../projects/models/project_requests.dart' show formatApiDate;
import '../models/report.dart';
import 'reports_api.dart';

/// Reports over [ReportsApi]. Throws only [ApiException].
class ReportsRepository {
  ReportsRepository(this._api);

  final ReportsApi _api;

  static String? _day(DateTime? d) => d == null ? null : formatApiDate(d);
  static int get _utcOffset => DateTime.now().timeZoneOffset.inMinutes;

  Future<Report> preview(ReportQuery q) => _guard(
    () async => (await _api.preview(
      q.type.name,
      from: _day(q.from),
      to: _day(q.to),
      projectId: q.projectId,
      utcOffset: _utcOffset,
    )).data,
  );

  Future<Uint8List> file(ReportQuery q, ReportFormat format) =>
      _guard(() async {
        final bytes = await _api.file(
          q.type.name,
          format: format.name,
          from: _day(q.from),
          to: _day(q.to),
          projectId: q.projectId,
          utcOffset: _utcOffset,
        );
        return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
      });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
