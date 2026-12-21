import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/widgets/state_views.dart';
import 'routes.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: LucideIcons.mapPinOff,
      title: 'Page not found',
      message: "There's nothing at $path.",
      action: ShadButton(
        onPressed: () => const HomeRoute().go(context),
        leading: const Icon(LucideIcons.house, size: 16),
        child: const Text('Back to dashboard'),
      ),
    );
  }
}
