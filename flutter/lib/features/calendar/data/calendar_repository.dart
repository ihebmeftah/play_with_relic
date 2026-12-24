import '../../../core/network/api_exception.dart';
import '../../projects/models/project_requests.dart' show formatApiDate;
import '../models/calendar.dart';
import '../models/meeting_request.dart';
import 'calendar_api.dart';

/// Calendar use cases over [CalendarApi]. Throws only [ApiException].
class CalendarRepository {
  CalendarRepository(this._api);

  final CalendarApi _api;

  /// Everything from day [from] to day [to], both included.
  Future<CalendarData> load(DateTime from, DateTime to) => _guard(
    () async =>
        (await _api.get(from: formatApiDate(from), to: formatApiDate(to))).data,
  );

  Future<List<Person>> people() =>
      _guard(() async => (await _api.people()).data);

  Future<Meeting> create(MeetingRequest request) =>
      _guard(() async => (await _api.create(request)).data);

  Future<Meeting> update(int id, MeetingRequest request) =>
      _guard(() async => (await _api.update(id, request)).data);

  Future<void> delete(int id) => _guard(() => _api.delete(id));

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
