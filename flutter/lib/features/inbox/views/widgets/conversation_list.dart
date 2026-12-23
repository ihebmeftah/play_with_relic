import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/models/user.dart';
import '../../controllers/inbox_controllers.dart';
import '../../data/inbox_socket.dart';
import '../../models/inbox.dart';
import 'contact_avatar.dart';

/// "14:05" today, "Mar 3" otherwise.
String messageTime(DateTime at, {DateTime? now}) {
  final local = at.toLocal();
  final today = now ?? DateTime.now();
  final sameDay =
      local.year == today.year &&
      local.month == today.month &&
      local.day == today.day;
  return sameDay
      ? DateFormat.Hm().format(local)
      : DateFormat.MMMd().format(local);
}

/// The inbox list: search, then one tile per contact.
class ConversationList extends ConsumerStatefulWidget {
  const ConversationList({super.key, this.selected});

  /// The open conversation (highlighted).
  final AccountRef? selected;

  @override
  ConsumerState<ConversationList> createState() => _ConversationListState();
}

class _ConversationListState extends ConsumerState<ConversationList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(inboxConversationsProvider);
    final me = ref.watch(inboxMeProvider);
    final live = ref.watch(inboxPresenceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Inbox',
                      style: context.text.h3.copyWith(letterSpacing: -0.5),
                    ),
                  ),
                  const LiveIndicator(),
                ],
              ),
              Gap.md,
              ShadInput(
                placeholder: const Text('Search people'),
                leading: const Icon(LucideIcons.search, size: 16),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ],
          ),
        ),
        Expanded(
          child: switch (conversations) {
            AsyncError(:final error) => ErrorView.fromError(
              error,
              onRetry: () => ref.invalidate(inboxConversationsProvider),
            ),
            AsyncValue(:final value?) when value.isEmpty => const EmptyState(
              icon: LucideIcons.users,
              title: 'Nobody to message yet',
              message: 'People in your workspace show up here.',
            ),
            AsyncValue(:final value?) => Builder(
              builder: (context) {
                final rows = [
                  for (final c in value)
                    if (_query.isEmpty ||
                        c.contact.name.toLowerCase().contains(_query) ||
                        c.contact.email.toLowerCase().contains(_query))
                      c,
                ];
                if (rows.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      'No one matches "$_query".',
                      textAlign: TextAlign.center,
                      style: context.text.muted,
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  itemCount: rows.length,
                  itemBuilder: (context, i) => _Tile(
                    conversation: rows[i],
                    me: me,
                    online:
                        rows[i].contact.isActive &&
                        presenceOf(
                          live,
                          rows[i].contact.ref,
                          online: rows[i].contact.online,
                        ).online,
                    selected: rows[i].contact.ref == widget.selected,
                  ),
                );
              },
            ),
            _ => const LoadingView(),
          },
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.conversation,
    required this.me,
    required this.online,
    required this.selected,
  });

  final Conversation conversation;
  final AccountRef? me;
  final bool online;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final c = conversation.contact;
    final last = conversation.lastMessage;
    final unread = conversation.unreadCount;
    final mine = last != null && last.sender == me;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: ShadButton.ghost(
        key: ValueKey('conversation-${c.ref.key}'),
        width: double.infinity,
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        backgroundColor: selected ? colors.accent : null,
        mainAxisAlignment: MainAxisAlignment.start,
        expands: true,
        onPressed: () => InboxRoute(contact: c.ref.key).go(context),
        leading: ContactAvatar(
          initials: c.initials,
          avatarUrl: c.avatarUrl,
          admin: c.role == UserRole.admin,
          online: online,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    c.name,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.small.copyWith(
                      fontWeight: unread > 0
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: colors.foreground,
                    ),
                  ),
                ),
                if (c.role == UserRole.admin) ...[
                  Gap.xs,
                  ShadBadge.outline(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Admin',
                      style: context.text.small.copyWith(fontSize: 10),
                    ),
                  ),
                ],
                const Spacer(),
                if (last != null)
                  Text(
                    messageTime(last.createdAt),
                    style: context.text.muted.copyWith(fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                if (mine) ...[
                  Icon(
                    last.seen ? LucideIcons.checkCheck : LucideIcons.check,
                    size: 13,
                    color: last.seen ? colors.primary : colors.mutedForeground,
                  ),
                  Gap.xs,
                ],
                Expanded(
                  child: Text(
                    last == null
                        ? c.canMessage
                              ? 'Say hello 👋'
                              : 'No inbox access'
                        : '${mine ? 'You: ' : ''}${last.preview}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.muted.copyWith(
                      fontSize: 13,
                      fontWeight: unread > 0 ? FontWeight.w600 : null,
                      color: unread > 0 ? colors.foreground : null,
                    ),
                  ),
                ),
                if (unread > 0) ...[Gap.sm, CountBadge(count: unread)],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dot + label: is the realtime connection up?
class LiveIndicator extends ConsumerWidget {
  const LiveIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(inboxConnectionProvider);
    final colors = context.colors;
    final (color, label, tip) = switch (status) {
      InboxSocketStatus.live => (
        colors.success,
        'Live',
        'Messages arrive instantly',
      ),
      InboxSocketStatus.connecting => (
        colors.warning,
        'Connecting',
        'Reconnecting to live updates…',
      ),
      InboxSocketStatus.offline => (
        colors.mutedForeground,
        'Offline',
        'Live updates are off',
      ),
    };
    return ShadTooltip(
      builder: (_) => Text(tip),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: context.text.muted.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
