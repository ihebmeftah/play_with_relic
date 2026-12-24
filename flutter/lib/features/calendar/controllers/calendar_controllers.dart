import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../auth/controllers/session_controller.dart';
import '../data/calendar_repository.dart';
import '../models/calendar.dart';
import '../models/meeting_request.dart';

part 'calendar_controllers.g.dart';

@Riverpod(keepAlive: true)
CalendarRepository calendarRepository(Ref ref) => getIt<CalendarRepository>();

/// The six weeks around [month] (its first day). Invalidate after a change
/// to a task or project made from the calendar.
@riverpod
Future<CalendarData> calendarMonth(Ref ref, DateTime month) {
  ref.watch(accessProvider);
  final days = monthGrid(month);
  return ref.watch(calendarRepositoryProvider).load(days.first, days.last);
}

/// Who can be invited to a meeting.
@riverpod
Future<List<Person>> meetingPeople(Ref ref) {
  ref.watch(accessProvider);
  return ref.watch(calendarRepositoryProvider).people();
}

/// Saves and deletes meetings, then refreshes the calendar. Each returns
/// `null` on success, or the error to show. Views must `ref.watch` it.
@riverpod
class MeetingController extends _$MeetingController {
  @override
  FutureOr<void> build() {}

  /// Creates a meeting, or saves meeting [id].
  Future<Object?> save(MeetingRequest request, {int? id}) => _run(
    (repo) => id == null ? repo.create(request) : repo.update(id, request),
  );

  Future<Object?> delete(int id) => _run((repo) => repo.delete(id));

  Future<Object?> _run(
    Future<Object?> Function(CalendarRepository repo) action,
  ) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => action(ref.read(calendarRepositoryProvider)),
    );
    if (!ref.mounted) return result.error;
    state = const AsyncData(null);
    if (!result.hasError) ref.invalidate(calendarMonthProvider);
    return result.error;
  }
}
