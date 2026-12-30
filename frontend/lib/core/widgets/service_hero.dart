import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';

/// A single locally bundled sheet keeps category lists to one decoded image.
class TradePhoto extends StatelessWidget {
  const TradePhoto({super.key, required this.slug, required this.fallback});
  final String slug;
  final Widget fallback;

  static const trades = [
    'plumber',
    'electrician',
    'ac-technician',
    'cleaner',
    'carpenter',
    'painter'
  ];

  @override
  Widget build(BuildContext context) {
    final index = trades.indexOf(slug.toLowerCase());
    if (index < 0) return Center(child: fallback);
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox.square(
          dimension: 504,
          child: OverflowBox(
            alignment: Alignment.center,
            minWidth: 1536,
            maxWidth: 1536,
            minHeight: 1024,
            maxHeight: 1024,
            child: Transform.translate(
              offset: Offset((1 - index % 3) * 512.0, index < 3 ? 256 : -256),
              child: Image.asset('assets/services/trades.jpg',
                  excludeFromSemantics: true),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfessionalPhoto extends StatelessWidget {
  const ProfessionalPhoto({super.key});
  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/services/professional.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        excludeFromSemantics: true,
        width: double.infinity,
      );
}

/// The copy determines the height. Large text and narrow screens stack vertically.
class ServiceHero extends StatelessWidget {
  const ServiceHero(
      {super.key,
      required this.label,
      required this.title,
      required this.message,
      this.action,
      this.vertical = false});
  final String label;
  final String title;
  final String message;
  final Widget? action;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final ink = context.colorScheme.onPrimary;
    return LayoutBuilder(builder: (context, bounds) {
      final split = !vertical && bounds.maxWidth >= 660;
      final copy = Padding(
        padding: EdgeInsets.all(split ? AppSpacing.xxxl : AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassPill(icon: Icons.home_repair_service_rounded, label: label),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                style: (split
                        ? AppTextStyles.displayLarge
                        : AppTextStyles.displayMedium)
                    .copyWith(color: ink)),
            const SizedBox(height: AppSpacing.sm),
            Text(message, style: AppTextStyles.bodyLarge.copyWith(color: ink)),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 245),
                  child: action!),
            ],
          ],
        ),
      );
      return GradientHeroBanner(
        padding: EdgeInsets.zero,
        child: split
            ? Stack(children: [
                Row(children: [
                  Expanded(flex: 55, child: copy),
                  const Spacer(flex: 45)
                ]),
                PositionedDirectional(
                    top: 8,
                    bottom: 8,
                    end: 8,
                    width: bounds.maxWidth * .45 - 8,
                    child: const ClipRRect(
                        borderRadius: AppRadius.roundedXl,
                        child: ProfessionalPhoto())),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AspectRatio(
                    aspectRatio: vertical ? 1.5 : 2.45,
                    child: const ProfessionalPhoto()),
                copy,
              ]),
      );
    });
  }
}

class AccessLayout extends StatelessWidget {
  const AccessLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: LayoutBuilder(builder: (context, box) {
          if (box.maxWidth < 820) {
            return ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: child);
          }
          return Row(children: [
            Expanded(
                flex: 5,
                child: ServiceHero(
                    label: context.l10n.appName,
                    title: context.l10n.welcomeHeadline,
                    message: context.l10n.welcomeMessage,
                    vertical: true)),
            const SizedBox(width: AppSpacing.huge),
            Expanded(flex: 6, child: child),
          ]);
        }),
      );
}
