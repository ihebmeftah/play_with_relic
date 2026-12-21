import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/widgets/theme_toggle.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../health/views/widgets/health_indicator.dart';

/// Split-screen layout for sign-in / sign-up: brand panel on the left
/// (wide screens only), form on the right.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 980;

    final formSide = Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              if (!wide) const AppLogo(size: 28),
              const Spacer(),
              HealthIndicator(compact: width < 600),
              Gap.xs,
              const ThemeToggle(),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xxl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: context.text.h2.copyWith(letterSpacing: -0.6),
                    ),
                    Gap.sm,
                    Text(subtitle, style: context.text.muted),
                    Gap.xxl,
                    child,
                    if (footer != null) ...[Gap.xl, footer!],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (!wide) return formSide;
    return Row(
      children: [
        const Expanded(flex: 5, child: _BrandPanel()),
        Expanded(flex: 6, child: formSide),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  static const _white = Color(0xFFFFFFFF);
  static const _whiteMuted = Color(0xCCFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.xl)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Soft glow blobs.
          const Positioned(
            top: -120,
            right: -80,
            child: _Glow(size: 360, color: Color(0x33FFFFFF)),
          ),
          const Positioned(
            bottom: -140,
            left: -100,
            child: _Glow(size: 420, color: Color(0x2238BDF8)),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl + AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(size: 32, onDark: true),
                const Spacer(),
                Text(
                  'Plan, track and ship\nwork — together.',
                  style: context.text.h1.copyWith(
                    color: _white,
                    height: 1.15,
                    letterSpacing: -1,
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
                Gap.lg,
                Text(
                  'Boards, priorities, deadlines and your team in one '
                  'focused workspace.',
                  style: context.text.lead.copyWith(color: _whiteMuted),
                ),
                Gap.xxl,
                const _PreviewCard()
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 500.ms)
                    .slideY(begin: 0.08),
                const Spacer(),
                Text(
                  '© ${DateTime.now().year} Taskflow',
                  style: context.text.small.copyWith(color: _whiteMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative, glassy mock of a task list (illustration only).
class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: AppRadius.card,
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: const Column(
        children: [
          _PreviewRow(
            title: 'Design review',
            tag: 'In progress',
            tagColor: Color(0xFFFBBF24),
            progress: 0.6,
          ),
          SizedBox(height: AppSpacing.md),
          _PreviewRow(
            title: 'API integration',
            tag: 'Done',
            tagColor: Color(0xFF4ADE80),
            progress: 1,
          ),
          SizedBox(height: AppSpacing.md),
          _PreviewRow(
            title: 'Sprint planning',
            tag: 'To do',
            tagColor: Color(0xFF93C5FD),
            progress: 0.15,
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.progress,
  });

  final String title;
  final String tag;
  final Color tagColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return Row(
      children: [
        Icon(
          progress >= 1 ? LucideIcons.circleCheck : LucideIcons.circle,
          size: 18,
          color: white,
        ),
        Gap.md,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.text.small.copyWith(
                  color: white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap.xs,
              ClipRRect(
                borderRadius: AppRadius.pill,
                child: SizedBox(
                  height: 4,
                  child: Stack(
                    children: [
                      Container(color: const Color(0x33FFFFFF)),
                      FractionallySizedBox(
                        widthFactor: progress,
                        child: Container(color: white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap.md,
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: tagColor.withValues(alpha: 0.2),
            borderRadius: AppRadius.pill,
          ),
          child: Text(
            tag,
            style: context.text.small.copyWith(color: tagColor, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
