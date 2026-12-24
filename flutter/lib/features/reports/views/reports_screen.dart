import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import '../../projects/controllers/projects_controllers.dart';
import '../../projects/models/project.dart';
import '../../projects/models/project_requests.dart' show noneSelected;
import '../controllers/reports_controllers.dart';
import '../models/report.dart';

/// Ready-made periods; [custom] shows two date pickers.
enum ReportPeriod {
  all('All dates'),
  thisMonth('This month'),
  lastMonth('Last month'),
  thisYear('This year'),
  custom('Custom');

  const ReportPeriod(this.label);

  final String label;

  /// First and last day, seen from [now] (`null` for [all] / [custom]).
  (DateTime?, DateTime?) range(DateTime now) => switch (this) {
    all || custom => (null, null),
    thisMonth => (
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1, 0),
    ),
    lastMonth => (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month, 0),
    ),
    thisYear => (DateTime(now.year), DateTime(now.year, 12, 31)),
  };
}

/// Reports: pick one, a period and a project; read it here or download it
/// as CSV, Word or PDF (made by the server).
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, this.type = ReportType.tasks});

  final ReportType type;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.all;
  DateTime? _from;
  DateTime? _to;
  int _project = noneSelected;

  Future<void> _download(ReportQuery query, ReportFormat format) async {
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(reportDownloadsProvider.notifier)
        .save(query, format);
    if (error != null) {
      toaster.apiError(error, title: 'Report not downloaded');
    } else {
      toaster.success('Report downloaded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).value;
    final types = [
      for (final t in ReportType.values)
        if (t != ReportType.team || (user?.canSeeTeam ?? false)) t,
    ];
    final type = types.contains(widget.type) ? widget.type : ReportType.tasks;
    final compact = context.screenSize == ScreenSize.compact;
    final projects =
        ref.watch(projectOptionsProvider).value ?? const <Project>[];

    final (from, to) = _period == ReportPeriod.custom
        ? (_from, _to)
        : _period.range(DateTime.now());
    final query = ReportQuery(
      type: type,
      from: from,
      to: to,
      projectId: _project == noneSelected ? null : _project,
    );
    final wrongOrder = from != null && to != null && to.isBefore(from);
    final provider = reportPreviewProvider(query);
    final downloading = ref.watch(reportDownloadsProvider);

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
                    'Reports',
                    style: context.text.h2.copyWith(letterSpacing: -0.8),
                  ),
                  Gap.xs,
                  Text(
                    'Read them here, or download them.',
                    style: context.text.muted,
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final f in ReportFormat.values)
                    ShadButton.outline(
                      key: ValueKey('download-${f.name}'),
                      onPressed: wrongOrder || downloading.contains(f)
                          ? null
                          : () => _download(query, f),
                      leading: downloading.contains(f)
                          ? const AppSpinner(size: 14)
                          : const Icon(LucideIcons.download, size: 16),
                      child: Text(f.label),
                    ),
                ],
              ),
            ],
          ),
          Gap.xl,
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              ShadSelect<ReportType>(
                key: ValueKey('report-type-${type.name}'),
                initialValue: type,
                minWidth: 140,
                options: [
                  for (final t in types)
                    ShadOption(value: t, child: Text(t.label)),
                ],
                selectedOptionBuilder: (_, t) => Text(t.label),
                onChanged: (t) => ReportsRoute(type: t?.name).go(context),
              ),
              ShadSelect<ReportPeriod>(
                key: const ValueKey('report-period'),
                initialValue: _period,
                minWidth: 140,
                options: [
                  for (final p in ReportPeriod.values)
                    ShadOption(value: p, child: Text(p.label)),
                ],
                selectedOptionBuilder: (_, p) => Text(p.label),
                onChanged: (p) =>
                    setState(() => _period = p ?? ReportPeriod.all),
              ),
              if (_period == ReportPeriod.custom) ...[
                ShadDatePicker(
                  selected: _from,
                  placeholder: const Text('From'),
                  allowDeselection: true,
                  onChanged: (d) => setState(() => _from = d),
                ),
                ShadDatePicker(
                  selected: _to,
                  placeholder: const Text('To'),
                  allowDeselection: true,
                  onChanged: (d) => setState(() => _to = d),
                ),
              ],
              ShadSelect<int>(
                key: const ValueKey('report-project'),
                initialValue: _project,
                minWidth: 180,
                options: [
                  const ShadOption(
                    value: noneSelected,
                    child: Text('Every project'),
                  ),
                  for (final p in projects)
                    ShadOption(value: p.id, child: Text(p.name)),
                ],
                selectedOptionBuilder: (_, id) => Text(
                  projects.where((p) => p.id == id).firstOrNull?.name ??
                      'Every project',
                  overflow: TextOverflow.ellipsis,
                ),
                onChanged: (id) =>
                    setState(() => _project = id ?? noneSelected),
              ),
            ],
          ),
          Gap.lg,
          if (wrongOrder)
            const EmptyState(
              icon: LucideIcons.calendarX,
              title: 'Check the dates',
              message: 'The last day is before the first one.',
            )
          else
            switch (ref.watch(provider)) {
              AsyncValue(:final value?) => _ReportView(report: value),
              AsyncError(:final error) => ErrorView.fromError(
                error,
                onRetry: () => ref.invalidate(provider),
              ),
              _ => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: LoadingView(message: 'Preparing the report…'),
              ),
            },
        ],
      ),
    );
  }
}

/// Headline figures and the table (its first [_shown] rows).
class _ReportView extends StatelessWidget {
  const _ReportView({required this.report});

  final Report report;

  static const _shown = 100;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final colors = context.colors;
    Widget cell(String text, ReportColumn column, {bool header = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            text,
            textAlign: column.numeric ? TextAlign.right : TextAlign.left,
            style: header
                ? context.text.muted.copyWith(fontSize: 12)
                : context.text.small.copyWith(fontWeight: FontWeight.w400),
          ),
        );
    final flex = r.columns.fold(0, (sum, c) => sum + c.flex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(r.title, style: context.text.h4),
        Text(r.subtitle, style: context.text.muted),
        Gap.md,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final f in r.summary)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: AppRadius.control,
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.label,
                      style: context.text.muted.copyWith(fontSize: 12),
                    ),
                    Text(f.value, style: context.text.h4),
                  ],
                ),
              ),
          ],
        ),
        Gap.lg,
        if (r.rows.isEmpty)
          const EmptyState(
            icon: LucideIcons.chartColumn,
            title: 'Nothing to report',
            message: 'Try another period or project.',
          )
        else ...[
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.border),
            ),
            // Scrolls sideways when the columns don't fit.
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: box.maxWidth > flex * 52 ? box.maxWidth : flex * 52,
                  child: Table(
                    columnWidths: {
                      for (final (i, c) in r.columns.indexed)
                        i: FlexColumnWidth(c.flex.toDouble()),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    border: TableBorder(
                      horizontalInside: BorderSide(color: colors.border),
                    ),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: colors.muted),
                        children: [
                          for (final c in r.columns)
                            cell(c.label, c, header: true),
                        ],
                      ),
                      for (final row in r.rows.take(_shown))
                        TableRow(
                          children: [
                            for (final (i, value) in row.indexed)
                              cell(value, r.columns[i]),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (r.rows.length > _shown) ...[
            Gap.sm,
            Text(
              'Showing the first $_shown of ${r.rows.length} rows. Downloads '
              'have them all.',
              style: context.text.muted,
            ),
          ],
        ],
      ],
    );
  }
}
