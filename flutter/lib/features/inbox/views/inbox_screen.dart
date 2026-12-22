import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/state_views.dart';
import '../models/inbox.dart';
import 'widgets/conversation_list.dart';
import 'widgets/thread_view.dart';

/// Direct messages with everyone in the workspace. Wide: list + thread
/// side by side. Narrow: the list, or the thread with a back button.
/// [contactKey] (`user:5`, from `?contact=`) is the open conversation.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key, this.contactKey});

  final String? contactKey;

  @override
  Widget build(BuildContext context) {
    final contact = AccountRef.tryParse(contactKey);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        if (!wide) {
          return contact == null
              ? const ConversationList()
              : ThreadView(
                  key: ValueKey(contact),
                  contact: contact,
                  showBack: true,
                );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 340, child: ConversationList(selected: contact)),
            Container(width: 1, color: context.colors.border),
            Expanded(
              child: contact == null
                  ? const EmptyState(
                      icon: LucideIcons.messagesSquare,
                      title: 'Pick a conversation',
                      message:
                          'Messages arrive live. Unread ones are marked '
                          'with a badge.',
                    )
                  : ThreadView(key: ValueKey(contact), contact: contact),
            ),
          ],
        );
      },
    );
  }
}
