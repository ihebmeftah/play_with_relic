import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/app_text_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../inbox/models/inbox.dart' show AccountRef;
import '../../../inbox/views/widgets/contact_avatar.dart';
import '../../../projects/controllers/projects_controllers.dart';
import '../../../projects/models/project.dart';
import '../../../projects/models/project_requests.dart' show noneSelected;
import '../../../team/views/widgets/confirm_delete.dart';
import '../../controllers/calendar_controllers.dart';
import '../../models/calendar.dart';
import '../../models/meeting_request.dart';
import 'entry_style.dart';

/// Opens [meeting] (a form if the account may edit it, else its details),
/// or a new one on [day].
Future<void> showMeetingDialog(
  BuildContext context, {
  Meeting? meeting,
  DateTime? day,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => meeting == null || meeting.canEdit
      ? MeetingFormDialog(meeting: meeting, day: day)
      : MeetingDetailsDialog(meeting: meeting),
);

final _dateFormat = DateFormat.yMMMd();

/// "45 min", "1 h 30 min".
String _length(int minutes) => [
  if (minutes >= 60) '${minutes ~/ 60} h',
  if (minutes % 60 > 0) '${minutes % 60} min',
].join(' ');

class MeetingFormDialog extends ConsumerStatefulWidget {
  const MeetingFormDialog({super.key, this.meeting, this.day});

  final Meeting? meeting;
  final DateTime? day;

  @override
  ConsumerState<MeetingFormDialog> createState() => _MeetingFormDialogState();
}

class _MeetingFormDialogState extends ConsumerState<MeetingFormDialog>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {
    'title',
    'description',
    'location',
    'projectId',
  };

  static final Validator _title = Validators.compose([
    Validators.required('Enter a title'),
    (v) => v.trim().length > 200 ? 'Must be at most 200 characters' : null,
  ]);

  static const _lengths = [15, 30, 45, 60, 90, 120, 180, 240, 480];

  late final _attendees = <AccountRef, Attendee>{
    for (final a in widget.meeting?.attendees ?? const <Attendee>[])
      a.person.ref: a,
  };

  bool get _editing => widget.meeting != null;

  /// Start time in minutes after midnight: the meeting's, or the next half
  /// hour today, or 9:00 on another day.
  late final int _initialTime = () {
    if (widget.meeting case final m?) {
      return m.startsAt.hour * 60 + m.startsAt.minute;
    }
    final now = DateTime.now();
    if (widget.day != null && widget.day != dayOf(now)) return 9 * 60;
    final next = ((now.hour * 60 + now.minute) ~/ 30 + 1) * 30;
    return next < 24 * 60 ? next : 23 * 60 + 30;
  }();

  late final int _initialLength = switch (widget.meeting) {
    final m? => m.endsAt.difference(m.startsAt).inMinutes,
    null => 60,
  };

  String? _textOf(Map<String, dynamic> form, String id) {
    final text = (form[id] as String? ?? '').trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    clearServerErrors();
    final state = formKey.currentState;
    if (state == null || !state.saveAndValidate()) return;
    final form = Map<String, dynamic>.of(state.value);
    final day = form['date'] as DateTime;
    final minutes = form['time'] as int;
    final start = DateTime(
      day.year,
      day.month,
      day.day,
      minutes ~/ 60,
      minutes % 60,
    );
    final project = form['projectId'] as int?;
    final request = MeetingRequest(
      title: _textOf(form, 'title')!,
      description: _textOf(form, 'description'),
      location: _textOf(form, 'location'),
      startsAt: start,
      endsAt: start.add(Duration(minutes: form['length'] as int)),
      projectId: project == noneSelected ? null : project,
      attendees: {
        for (final MapEntry(:key, :value) in _attendees.entries)
          key: value.required,
      },
    );

    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final error = await ref
        .read(meetingControllerProvider.notifier)
        .save(request, id: widget.meeting?.id);
    if (error != null) {
      if (!mounted) return;
      showSubmitError(
        error,
        toaster: toaster,
        overrides: (e) {
          final problem = e.fieldErrors['attendees'];
          if (problem == null) return false;
          toaster.error('Check the people', description: problem);
          return true;
        },
      );
      return;
    }
    navigator.pop();
    toaster.success(_editing ? 'Meeting updated' : 'Meeting scheduled');
  }

  Future<void> _delete() async {
    final m = widget.meeting!;
    final ok = await confirmDelete(
      context,
      title: 'Delete ${m.title}?',
      message: 'It disappears from the calendar of everyone invited.',
    );
    if (!ok || !mounted) return;
    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final error = await ref
        .read(meetingControllerProvider.notifier)
        .delete(m.id);
    if (error != null) {
      toaster.apiError(ApiException.from(error));
      return;
    }
    navigator.pop();
    toaster.success('Meeting deleted');
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(meetingControllerProvider).isLoading;
    final meeting = widget.meeting;
    final me = ref.watch(sessionControllerProvider).value;
    final projects =
        ref.watch(projectOptionsProvider).value ?? const <Project>[];
    // The organizer attends anyway.
    final organizer = _editing
        ? meeting!.organizer?.ref
        : me == null
        ? null
        : AccountRef.of(me);
    final people = [
      for (final p
          in ref.watch(meetingPeopleProvider).value ?? const <Person>[])
        if (p.ref != organizer && !_attendees.containsKey(p.ref)) p,
    ];
    final times = {
      for (var t = 0; t < 24 * 60; t += 15) t,
      _initialTime,
    }.toList()..sort();
    final lengths = {..._lengths, _initialLength}.toList()..sort();
    String time(int t) =>
        '${'${t ~/ 60}'.padLeft(2, '0')}:${'${t % 60}'.padLeft(2, '0')}';

    return ShadDialog(
      title: Text(_editing ? 'Edit meeting' : 'New meeting'),
      description: Text(
        _editing
            ? 'Changes show in the calendar of everyone invited.'
            : 'It shows in the calendar of everyone you invite.',
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      actions: [
        if (_editing)
          ShadButton.destructive(
            onPressed: busy ? null : _delete,
            leading: const Icon(LucideIcons.trash2, size: 16),
            child: const Text('Delete'),
          ),
        ShadButton.outline(
          onPressed: busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        LoadingButton(
          label: _editing ? 'Save' : 'Schedule',
          loadingLabel: 'Saving…',
          loading: busy,
          onPressed: _submit,
        ),
      ],
      child: ShadForm(
        key: formKey,
        enabled: !busy,
        onChanged: clearServerErrors,
        initialValue: {
          'title': meeting?.title ?? '',
          'location': meeting?.location ?? '',
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'title',
                label: 'Title',
                placeholder: 'Sprint planning',
                leadingIcon: LucideIcons.calendarDays,
                validator: _title,
                autofocus: !_editing,
              ),
              Gap.lg,
              ShadDatePickerFormField(
                id: 'date',
                label: const Text('Date'),
                initialValue: meeting == null
                    ? widget.day ?? dayOf(DateTime.now())
                    : dayOf(meeting.startsAt),
                formatDate: _dateFormat.format,
                width: double.infinity,
                validator: (d) => d == null ? 'Pick a date' : null,
              ),
              Gap.lg,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ShadSelectFormField<int>(
                      id: 'time',
                      label: const Text('Starts at'),
                      initialValue: _initialTime,
                      minWidth: double.infinity,
                      maxHeight: 280,
                      options: [
                        for (final t in times)
                          ShadOption(value: t, child: Text(time(t))),
                      ],
                      selectedOptionBuilder: (_, t) => Text(time(t)),
                    ),
                  ),
                  Gap.md,
                  Expanded(
                    child: ShadSelectFormField<int>(
                      id: 'length',
                      label: const Text('Duration'),
                      initialValue: _initialLength,
                      minWidth: double.infinity,
                      options: [
                        for (final l in lengths)
                          ShadOption(value: l, child: Text(_length(l))),
                      ],
                      selectedOptionBuilder: (_, l) => Text(_length(l)),
                    ),
                  ),
                ],
              ),
              Gap.lg,
              AppTextField(
                id: 'location',
                label: 'Location',
                placeholder: 'A room or a link',
                leadingIcon: LucideIcons.mapPin,
                validator: Validators.maxLength(300),
              ),
              Gap.lg,
              ShadSelectFormField<int>(
                id: 'projectId',
                label: const Text('Project'),
                initialValue: meeting?.project?.id ?? noneSelected,
                minWidth: double.infinity,
                options: [
                  const ShadOption(
                    value: noneSelected,
                    child: Text('No project'),
                  ),
                  for (final p in projects)
                    ShadOption(value: p.id, child: Text(p.name)),
                ],
                selectedOptionBuilder: (_, id) => Text(
                  projects.where((p) => p.id == id).firstOrNull?.name ??
                      (id == noneSelected
                          ? 'No project'
                          : meeting?.project?.name ?? 'Project'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Gap.lg,
              Text('People', style: context.text.small),
              Gap.sm,
              for (final a in _attendees.values)
                _AttendeeRow(
                  key: ValueKey('attendee-${a.person.ref.key}'),
                  attendee: a,
                  enabled: !busy,
                  onRequired: (required) => setState(
                    () => _attendees[a.person.ref] = Attendee(
                      person: a.person,
                      required: required,
                    ),
                  ),
                  onRemove: () =>
                      setState(() => _attendees.remove(a.person.ref)),
                ),
              // A new key after each pick: the select starts empty again.
              ShadSelect<AccountRef>(
                key: ValueKey('add-people-${_attendees.length}'),
                enabled: !busy && people.isNotEmpty,
                minWidth: double.infinity,
                maxHeight: 240,
                placeholder: Text(
                  people.isEmpty ? 'Nobody else to invite' : 'Invite someone',
                ),
                options: [
                  for (final p in people)
                    ShadOption(
                      value: p.ref,
                      child: Text('${p.name} · ${p.email}'),
                    ),
                ],
                selectedOptionBuilder: (_, _) => const Text('Invite someone'),
                onChanged: (ref) {
                  final person = people.where((p) => p.ref == ref).firstOrNull;
                  if (person == null) return;
                  setState(
                    () => _attendees[person.ref] = Attendee(
                      person: person,
                      required: true,
                    ),
                  );
                },
              ),
              Gap.lg,
              ShadTextareaFormField(
                id: 'description',
                label: const Text('Description'),
                placeholder: const Text('Agenda, links…'),
                initialValue: meeting?.description ?? '',
                minHeight: 72,
                validator: Validators.maxLength(2000),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An invited person: required / optional, and a remove button.
class _AttendeeRow extends StatelessWidget {
  const _AttendeeRow({
    super.key,
    required this.attendee,
    required this.enabled,
    required this.onRequired,
    required this.onRemove,
  });

  final Attendee attendee;
  final bool enabled;
  final ValueChanged<bool> onRequired;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = attendee.person;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          ContactAvatar(initials: p.initials, avatarUrl: p.avatarUrl, size: 28),
          Gap.sm,
          Expanded(
            child: Text(
              p.name,
              style: context.text.small,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Gap.sm,
          ShadSelect<bool>(
            initialValue: attendee.required,
            enabled: enabled,
            minWidth: 108,
            options: const [
              ShadOption(value: true, child: Text('Required')),
              ShadOption(value: false, child: Text('Optional')),
            ],
            selectedOptionBuilder: (_, v) => Text(v ? 'Required' : 'Optional'),
            onChanged: (v) => onRequired(v ?? true),
          ),
          ShadIconButton.ghost(
            icon: Icon(
              LucideIcons.x,
              size: 16,
              semanticLabel: 'Remove ${p.name}',
            ),
            onPressed: enabled ? onRemove : null,
          ),
        ],
      ),
    );
  }
}

/// A meeting the account can read but not change.
class MeetingDetailsDialog extends StatelessWidget {
  const MeetingDetailsDialog({super.key, required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final m = meeting;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: context.colors.mutedForeground),
          Gap.md,
          Expanded(child: Text(text, style: context.text.small)),
        ],
      ),
    );
    String names({required bool required}) => m.attendees
        .where((a) => a.required == required)
        .map((a) => a.person.name)
        .join(', ');
    final (required, optional) = (
      names(required: true),
      names(required: false),
    );

    return ShadDialog(
      title: Text(m.title),
      description: Text(
        '${_dateFormat.format(m.startsAt)}, ${meetingTimes(m)}',
      ),
      constraints: const BoxConstraints(maxWidth: 480),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (m.organizer case final o?)
              line(LucideIcons.userRound, 'Organised by ${o.name}'),
            if (required.isNotEmpty)
              line(LucideIcons.users, 'Required: $required'),
            if (optional.isNotEmpty)
              line(LucideIcons.users, 'Optional: $optional'),
            if (m.location case final location?)
              line(LucideIcons.mapPin, location),
            if (m.project case final p?) line(LucideIcons.folderKanban, p.name),
            if (m.description case final d?)
              line(LucideIcons.textAlignStart, d),
          ],
        ),
      ),
    );
  }
}
