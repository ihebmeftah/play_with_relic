import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../../attachments/controllers/attachments_controllers.dart';
import '../../auth/controllers/session_controller.dart';
import '../../projects/models/project_requests.dart' show formatApiDate;
import '../data/reports_repository.dart';
import '../models/report.dart';

part 'reports_controllers.g.dart';

@Riverpod(keepAlive: true)
ReportsRepository reportsRepository(Ref ref) => getIt<ReportsRepository>();

/// A report's content, for the screen.
@riverpod
Future<Report> reportPreview(Ref ref, ReportQuery query) {
  ref.watch(accessProvider);
  return ref.watch(reportsRepositoryProvider).preview(query);
}

/// Downloads reports; state = the formats in progress.
@Riverpod(keepAlive: true)
class ReportDownloads extends _$ReportDownloads {
  @override
  Set<ReportFormat> build() => const {};

  /// Returns `null` on success, or the error to toast.
  Future<Object?> save(ReportQuery query, ReportFormat format) async {
    if (state.contains(format)) return null;
    state = {...state, format};
    try {
      final bytes = await ref
          .read(reportsRepositoryProvider)
          .file(query, format);
      ref
          .read(fileSaverProvider)
          .save(
            bytes,
            '${query.type.name}-report-${formatApiDate(DateTime.now())}'
            '.${format.name}',
          );
      return null;
    } catch (e) {
      return e;
    } finally {
      state = {...state}..remove(format);
    }
  }
}
