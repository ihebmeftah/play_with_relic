import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../auth/controllers/session_controller.dart';
import '../../calendar/controllers/calendar_controllers.dart';
import '../../calendar/views/widgets/entry_style.dart';
import '../../calendar/views/widgets/meeting_dialog.dart';
import '../../home/controllers/dashboard_controllers.dart';
import '../../tasks/views/widgets/task_form_dialog.dart';
import '../controllers/search_controllers.dart';
import '../models/search_results.dart';

/// Opens the search, then whatever was picked. [context] and [ref] must
/// outlive the dialog (the shell's do).
Future<void> openSearch(BuildContext context, WidgetRef ref) async {
  final hit = await showShadDialog<SearchHit>(
    context: context,
    builder: (_) => const SearchDialog(),
  );
  if (hit == null || !context.mounted) return;
  switch (hit) {
    case TaskHit(:final task):
      await showTaskDialog(context, task: task);
      if (!context.mounted) return;
      ref
        ..invalidate(calendarMonthProvider)
        ..invalidate(dashboardProvider);
    case ProjectHit(:final project):
      ProjectDetailRoute(id: project.id).go(context);
    case MeetingHit(:final meeting):
      await showMeetingDialog(context, meeting: meeting);
    case PersonHit(:final person, :final canMessage):
      final user = ref.read(sessionControllerProvider).value;
      if (canMessage) {
        InboxRoute(contact: person.ref.key).go(context);
      } else if (user?.canSeeTeam ?? false) {
        const TeamRoute().go(context);
      } else {
        ref.read(toasterProvider).info(person.name, description: person.email);
      }
  }
}

/// Type to search, arrows + Enter (or a click) to pick. Pops the picked
/// [SearchHit].
class SearchDialog extends ConsumerStatefulWidget {
  const SearchDialog({super.key});

  @override
  ConsumerState<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends ConsumerState<SearchDialog> {
  Timer? _debounce;
  String _query = '';
  int _active = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _active = 0;
      });
    });
  }

  KeyEventResult _onKey(KeyEvent event, List<SearchHit> hits) {
    if (event is KeyUpEvent || hits.isEmpty) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        setState(() => _active = (_active + 1) % hits.length);
      case LogicalKeyboardKey.arrowUp:
        setState(() => _active = (_active - 1) % hits.length);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        Navigator.of(context).pop(hits[_active]);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty
        ? null
        : ref.watch(searchResultsProvider(_query));
    final groups =
        results?.value?.groups ?? const <(String, List<SearchHit>)>[];
    final hits = [for (final (_, list) in groups) ...list];
    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(text, style: context.text.muted, textAlign: TextAlign.center),
    );

    var index = 0;
    return ShadDialog(
      title: const Text('Search'),
      constraints: const BoxConstraints(maxWidth: 560),
      child: Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) => _onKey(event, hits),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Gap.sm,
            ShadInput(
              key: const ValueKey('search-input'),
              autofocus: true,
              maxLength: 100,
              placeholder: const Text('Tasks, projects, meetings, people…'),
              leading: const Icon(LucideIcons.search, size: 16),
              trailing: results?.isLoading ?? false
                  ? const AppSpinner(size: 14)
                  : null,
              onChanged: _onChanged,
            ),
            Gap.sm,
            switch (results) {
              null => note('Search everything you can see.'),
              AsyncValue(hasValue: true) when hits.isEmpty => note(
                'Nothing found for “$_query”.',
              ),
              AsyncError(:final error) => note(
                ApiException.from(error).message,
              ),
              _ => const SizedBox.shrink(),
            },
            for (final (title, list) in groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                  AppSpacing.xs,
                ),
                child: Text(
                  title,
                  style: context.text.muted.copyWith(fontSize: 12),
                ),
              ),
              for (final hit in list)
                _HitRow(
                  hit: hit,
                  active: index++ == _active,
                  onTap: () => Navigator.of(context).pop(hit),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.active, required this.onTap});

  final SearchHit hit;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, title, details) = switch (hit) {
      TaskHit(:final task) => (
        LucideIcons.squareCheckBig,
        task.title,
        [task.status.label, ?task.project?.name].join(' · '),
      ),
      ProjectHit(:final project) => (
        LucideIcons.folderKanban,
        project.name,
        project.status.label,
      ),
      MeetingHit(:final meeting) => (
        LucideIcons.calendarDays,
        meeting.title,
        '${DateFormat.yMMMd().format(meeting.startsAt)}, '
            '${meetingTimes(meeting)}',
      ),
      PersonHit(:final person) => (
        LucideIcons.userRound,
        person.name,
        person.email,
      ),
    };
    return Semantics(
      button: true,
      selected: active,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: active ? context.colors.accent : null,
              borderRadius: AppRadius.control,
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: context.colors.mutedForeground),
                Gap.md,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.small,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        details,
                        style: context.text.muted.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the search on ⌘K / Ctrl+K anywhere in [child], whatever has the
/// focus.
class SearchShortcut extends ConsumerStatefulWidget {
  const SearchShortcut({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SearchShortcut> createState() => _SearchShortcutState();
}

class _SearchShortcutState extends ConsumerState<SearchShortcut> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.keyK ||
        !(keyboard.isMetaPressed || keyboard.isControlPressed)) {
      return false;
    }
    // Not over another dialog (or a second search). Still handled, so the
    // browser doesn't use the keys for its own search.
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      unawaited(openSearch(context, ref));
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
