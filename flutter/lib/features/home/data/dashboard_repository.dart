import '../../../core/network/api_exception.dart';
import '../../projects/models/project_requests.dart' show formatApiDate;
import '../models/dashboard.dart';
import 'dashboard_api.dart';

/// Dashboard use cases over [DashboardApi]. Throws only [ApiException].
class DashboardRepository {
  DashboardRepository(this._api);

  final DashboardApi _api;

  /// The overview for the local day of [now] (default: now).
  Future<Dashboard> load({DateTime? now}) async {
    try {
      final today = formatApiDate(now ?? DateTime.now());
      return (await _api.get(today: today)).data;
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
