import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/presence.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/models/user.dart';
import '../../controllers/inbox_controllers.dart';
import '../../models/inbox.dart';
import 'contact_avatar.dart';
import 'conversation_list.dart' show messageTime;

/// Longest message the API accepts.
const maxMessageLength = 4000;

/// One open conversation: header, messages (newest at the bottom, older
/// pages on demand), "seen" ticks and the composer.
class ThreadView extends ConsumerWidget {
  const ThreadView({super.key, required this.contact, this.showBack = false});

  final AccountRef contact;

  /// Compact layout: a back button to the list.
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = inboxThreadProvider(contact);
    final thread = ref.watch(provider);
    final me = ref.watch(inboxMeProvider);
    final info = ref
        .watch(inboxConversationsProvider)
        .value
        ?.where((c) => c.contact.ref == contact)
        .firstOrNull
        ?.contact;
    final presence = info == null
        ? null
        : presenceOf(
            ref.watch(inboxPresenceProvider),
            contact,
            online: info.online,
            lastSeenAt: info.lastSeenAt,
          );
    final active = info?.isActive ?? true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          contact: contact,
          info: info,
          presence: presence,
          showBack: showBack,
        ),
        const ShadSeparator.horizontal(margin: EdgeInsets.zero),
        Expanded(
          child: switch (thread) {
            AsyncError(:final error)
                when error is ApiException &&
                    error.kind == ApiErrorKind.notFound =>
              const EmptyState(
                icon: LucideIcons.userX,
                title: 'Conversation not found',
                message: 'This person is not in your workspace.',
              ),
            AsyncError(:final error) => ErrorView.fromError(
              error,
              onRetry: () => ref.invalidate(provider),
            ),
            AsyncValue(:final value?) when me != null => _Messages(
              thread: value,
              me: me,
              name: info?.name,
              onLoadOlder: () async {
                final error = await ref.read(provider.notifier).loadOlder();
                if (error != null) ref.read(toasterProvider).apiError(error);
              },
            ),
            _ => const LoadingView(message: 'Loading messages…'),
          },
        ),
        if (thread.hasValue)
          if (active) _Composer(contact: contact) else const _Deactivated(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.contact,
    this.info,
    this.presence,
    required this.showBack,
  });

  final AccountRef contact;
  final Contact? info;
  final Presence? presence;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final c = info;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          if (showBack) ...[
            ShadIconButton.ghost(
              icon: const Icon(LucideIcons.arrowLeft, size: 18),
              onPressed: () => const InboxRoute().go(context),
            ),
            Gap.xs,
          ],
          ContactAvatar(
            initials: c?.initials ?? '?',
            avatarUrl: c?.avatarUrl,
            admin: contact.role == UserRole.admin,
            online: (c?.isActive ?? false) && (presence?.online ?? false),
          ),
          Gap.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c?.name ?? '…',
                  overflow: TextOverflow.ellipsis,
                  style: context.text.p.copyWith(fontWeight: FontWeight.w600),
                ),
                if (c != null)
                  Row(
                    children: [
                      PresenceText(
                        key: const ValueKey('thread-presence'),
                        online: presence?.online ?? false,
                        lastSeenAt: presence?.lastSeenAt,
                        active: c.isActive,
                        tracksLastSeen: c.role == UserRole.user,
                      ),
                      Flexible(
                        child: Text(
                          c.role == UserRole.admin
                              ? ' · ${c.email} · Admin'
                              : ' · ${c.email}',
                          overflow: TextOverflow.ellipsis,
                          style: context.text.muted.copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages({
    required this.thread,
    required this.me,
    required this.name,
    required this.onLoadOlder,
  });

  final ThreadState thread;
  final AccountRef me;
  final String? name;
  final VoidCallback onLoadOlder;

  @override
  Widget build(BuildContext context) {
    final messages = thread.messages;
    if (messages.isEmpty) {
      return EmptyState(
        icon: LucideIcons.messageCircle,
        title: 'No messages yet',
        message: 'Start the conversation${name == null ? '' : ' with $name'}.',
      );
    }
    // The last message I sent that they have seen gets a "Seen" label.
    final lastSeenMine = messages
        .where((m) => m.sender == me && m.seen)
        .lastOrNull
        ?.id;
    final extra = thread.hasMore ? 1 : 0;

    // Reversed: index 0 is the newest message, at the bottom.
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: messages.length + extra,
      itemBuilder: (context, i) {
        if (i == messages.length) {
          return Center(
            child: ShadButton.ghost(
              size: ShadButtonSize.sm,
              onPressed: thread.loadingOlder ? null : onLoadOlder,
              child: Text(
                thread.loadingOlder ? 'Loading…' : 'Load older messages',
              ),
            ),
          );
        }
        final m = messages[messages.length - 1 - i];
        final previous = i + 1 < messages.length
            ? messages[messages.length - 2 - i]
            : null;
        final grouped = previous != null && previous.sender == m.sender;
        return Padding(
          padding: EdgeInsets.only(top: grouped ? 2 : AppSpacing.md),
          child: MessageBubble(
            message: m,
            mine: m.sender == me,
            showSeen: m.id == lastSeenMine,
          ),
        );
      },
    );
  }
}

/// One message. Mine: right, primary; theirs: left, muted. Mine carry a
/// tick (sent) or double tick (seen).
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    this.showSeen = false,
  });

  final Message message;
  final bool mine;
  final bool showSeen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = mine ? colors.primaryForeground : colors.foreground;
    final meta = mine
        ? colors.primaryForeground.withValues(alpha: 0.75)
        : colors.mutedForeground;

    return Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.78),
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: mine ? colors.primary : colors.muted,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppRadius.lg),
                  topRight: const Radius.circular(AppRadius.lg),
                  bottomLeft: Radius.circular(mine ? AppRadius.lg : 4),
                  bottomRight: Radius.circular(mine ? 4 : AppRadius.lg),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: Text(
                      message.body,
                      style: context.text.p.copyWith(color: fg, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        messageTime(message.createdAt),
                        style: context.text.small.copyWith(
                          fontSize: 10,
                          color: meta,
                        ),
                      ),
                      if (mine) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.seen
                              ? LucideIcons.checkCheck
                              : LucideIcons.check,
                          key: ValueKey(
                            'tick-${message.id}-${message.seen ? 'seen' : 'sent'}',
                          ),
                          size: 13,
                          color: meta,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showSeen)
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 2),
            child: Text(
              'Seen ${messageTime(message.readAt!)}',
              style: context.text.muted.copyWith(fontSize: 11),
            ),
          ),
      ],
    );
  }
}

/// In place of the composer: the contact can't receive messages.
class _Deactivated extends StatelessWidget {
  const _Deactivated();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Text(
        'This account is deactivated. You can read the conversation but '
        'not reply.',
        textAlign: TextAlign.center,
        style: context.text.muted,
      ),
    );
  }
}

class _Composer extends ConsumerStatefulWidget {
  const _Composer({required this.contact});

  final AccountRef contact;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _canSend =>
      !_sending &&
      _controller.text.trim().isNotEmpty &&
      _controller.text.length <= maxMessageLength;

  Future<void> _send() async {
    if (!_canSend) return;
    final body = _controller.text.trim();
    setState(() => _sending = true);
    final error = await ref
        .read(inboxThreadProvider(widget.contact).notifier)
        .send(body);
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      ref.read(toasterProvider).apiError(error, title: 'Message not sent');
      return;
    }
    _controller.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tooLong = _controller.text.length > maxMessageLength;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: ShadInput(
                  key: const ValueKey('message-input'),
                  controller: _controller,
                  focusNode: _focus,
                  placeholder: const Text('Write a message…'),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  autofocus: true,
                ),
              ),
              Gap.sm,
              ShadIconButton(
                key: const ValueKey('send-message'),
                icon: _sending
                    ? const SizedBox.square(
                        dimension: 16,
                        child: ShadProgress(),
                      )
                    : const Icon(LucideIcons.sendHorizontal, size: 18),
                onPressed: _canSend ? _send : null,
              ),
            ],
          ),
          if (tooLong)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Messages can be at most $maxMessageLength characters.',
                style: context.text.small.copyWith(
                  color: context.colors.destructive,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
