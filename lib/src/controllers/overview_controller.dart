import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/day_query.dart';
import '../core/http/json_response.dart';
import '../dtos/calendar/calendar_response_dto.dart';
import '../dtos/search/search_response_dto.dart';
import '../middleware/authenticate.dart';
import '../services/calendar_service.dart';
import '../services/search_service.dart';

/// HTTP layer for the read-only views across resources: the calendar and
/// the search bar.
class OverviewController {
  OverviewController(this._calendar, this._search);

  final CalendarService _calendar;
  final SearchService _search;

  static const _maxQuery = 100;

  /// GET /api/v1/calendar?from=YYYY-MM-DD&to=YYYY-MM-DD
  Future<Response> calendar(Request req) async {
    final query = req.url.queryParameters;
    DateTime day(String key) =>
        dayQuery(query, key) ?? (throw ValidationException({key: 'Required'}));
    final view = await _calendar.between(req.account, day('from'), day('to'));
    return JsonResponse.ok({
      'data': CalendarResponseDto.fromView(view).toJson(),
    });
  }

  /// GET /api/v1/search?q=
  Future<Response> search(Request req) async {
    final q = req.url.queryParameters['q'] ?? '';
    if (q.length > _maxQuery) {
      throw ValidationException({'q': 'At most $_maxQuery characters'});
    }
    final results = await _search.search(req.account, q);
    return JsonResponse.ok({
      'data': SearchResponseDto.fromResults(results).toJson(),
    });
  }
}
