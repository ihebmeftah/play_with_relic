import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../../tasks/views/widgets/task_form_dialog.dart';
import '../controllers/calendar_controllers.dart';
import '../models/calendar.dart';
import 'widgets/day_panel.dart';
import 'widgets/entry_style.dart';
import 'widgets/meeting_dialog.dart';
import 'widgets/month_grid.dart';

/// One month of project dates, task due dates and meetings, with the
/// selected day in full next to it (below it when narrow).
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _selected = dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  final _hidden = <CalendarKind>{};

  void _select(DateTime day) => setState(() {
    _selected = day;
    _month = DateTime(day.year, day.month);
  });

  /// Shows another month, selecting today in the current one, else its
  /// first day.
  void _go(DateTime month) {
    final today = dayOf(DateTime.now());
    _select(
      today.year == month.year && today.month == month.month
          ? today
          : DateTime(month.year, month.month),
    );
  }

  Future<void> _open(CalendarEntry entry) async {
    switch (entry) {
      case MeetingEntry(:final meeting):
        await showMeetingDialog(context, meeting: meeting);
      case TaskEntry(:final task):
        await showTaskDialog(context, task: task);
        if (mounted) ref.invalidate(calendarMonthProvider);
      case ProjectEntry(:final project):
        ProjectDetailRoute(id: project.id).go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).value;
    final canSchedule = user?.can(Permission.meetingsCreate) ?? false;
    final compact = context.screenSize == ScreenSize.compact;
    final provider = calendarMonthProvider(_month);
    final data = ref.watch(provider);

    List<CalendarEntry> entriesOn(DateTime day) => [
      for (final e in data.value?.on(day) ?? const <CalendarEntry>[])
        if (!_hidden.contains(e.kind)) e,
    ];

    final grid = MonthGrid(
      month: _month,
      selected: _selected,
      today: dayOf(DateTime.now()),
      entriesOn: entriesOn,
      onSelect: _select,
      onOpen: _open,
      compact: compact,
    );
    final panel = DayPanel(
      day: _selected,
      entries: entriesOn(_selected),
      onOpen: _open,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Calendar',
                    style: context.text.h2.copyWith(letterSpacing: -0.8),
                  ),
                  Gap.xs,
                  Text(
                    'Meetings, task due dates and project dates.',
                    style: context.text.muted,
                  ),
                ],
              ),
              if (canSchedule)
                ShadButton(
                  leading: const Icon(LucideIcons.plus, size: 16),
                  onPressed: () => showMeetingDialog(context, day: _selected),
                  child: const Text('New meeting'),
                ),
            ],
          ),
          Gap.xl,
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadIconButton.outline(
                    key: const ValueKey('previous-month'),
                    icon: const Icon(
                      LucideIcons.chevronLeft,
                      size: 16,
                      semanticLabel: 'Previous month',
                    ),
                    onPressed: () =>
                        _go(DateTime(_month.year, _month.month - 1)),
                  ),
                  Gap.xs,
                  ShadIconButton.outline(
                    key: const ValueKey('next-month'),
                    icon: const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      semanticLabel: 'Next month',
                    ),
                    onPressed: () =>
                        _go(DateTime(_month.year, _month.month + 1)),
                  ),
                  Gap.xs,
                  ShadButton.outline(
                    onPressed: () => _select(dayOf(DateTime.now())),
                    child: const Text('Today'),
                  ),
                  Gap.md,
                  Text(
                    DateFormat(compact ? 'MMM y' : 'MMMM y').format(_month),
                    style: context.text.large,
                  ),
                  if (data.isLoading) ...[
                    Gap.sm,
                    AppSpinner(size: 14, color: context.colors.primary),
                  ],
                ],
              ),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final kind in CalendarKind.values)
                    ShadCheckbox(
                      key: ValueKey('show-${kind.name}'),
                      value: !_hidden.contains(kind),
                      color: kindColor(context, kind),
                      onChanged: (on) => setState(
                        () => on ? _hidden.remove(kind) : _hidden.add(kind),
                      ),
                      label: Text(kind.label),
                    ),
                ],
              ),
            ],
          ),
          Gap.lg,
          if (data case AsyncError(:final error) when !data.hasValue)
            ErrorView.fromError(error, onRetry: () => ref.invalidate(provider))
          else if (context.screenSize == ScreenSize.expanded)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: grid),
                Gap.lg,
                SizedBox(width: 300, child: panel),
              ],
            )
          else ...[
            grid,
            Gap.lg,
            panel,
          ],
        ],
      ),
    );
  }
}
