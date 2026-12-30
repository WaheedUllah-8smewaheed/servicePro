import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';

abstract final class AppBreakpoints {
  static const double mobile = 640.0;
  static const double tablet = 1024.0;
  static const double desktop = 1200.0;

  static int gridColumns(double width, {int maxColumns = 3}) {
    if (width >= 1040) return maxColumns;
    if (width >= 680) return maxColumns >= 2 ? 2 : 1;
    return 1;
  }
}

/// MediaQuery-backed responsive helpers so every page adapts smoothly
/// to exact available window dimensions (phones, foldables, tablets, desktop/web).
extension ResponsiveMediaQuery on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  bool get isCompact => screenWidth < AppBreakpoints.mobile;
  bool get isMedium =>
      screenWidth >= AppBreakpoints.mobile &&
      screenWidth < AppBreakpoints.tablet;
  bool get isExpanded => screenWidth >= AppBreakpoints.tablet;
  bool get isNarrowPhone => screenWidth < 400;

  EdgeInsets get pagePadding => EdgeInsets.all(
        isExpanded
            ? AppSpacing.xxl
            : isCompact
                ? AppSpacing.md
                : AppSpacing.lg,
      );

  double get horizontalPadding => isExpanded
      ? AppSpacing.xxl
      : isCompact
          ? AppSpacing.md
          : AppSpacing.lg;

  int adaptiveGridColumns({int maxColumns = 3}) =>
      AppBreakpoints.gridColumns(screenWidth, maxColumns: maxColumns);
}

class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Adaptive navigation shell:
/// - `< 640px`: BottomNavigationBar (mobile UX)
/// - `640px..1023px`: Compact NavigationRail on the start edge (tablet UX)
/// - `>= 1024px`: Branded persistent sidebar with icons & labels (web/desktop UX)
class AdaptiveNavigationShell extends StatelessWidget {
  const AdaptiveNavigationShell({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.destinations,
    required this.roleLabel,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AdaptiveDestination> destinations;
  final String roleLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < AppBreakpoints.mobile) {
      final appColors = context.appColors;
      return Scaffold(
        body: child,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            border: Border(top: BorderSide(color: appColors.border)),
            boxShadow: appColors.cardShadows,
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            backgroundColor: context.colorScheme.surface,
            elevation: 0,
            selectedItemColor: context.colorScheme.primary,
            unselectedItemColor: context.colorScheme.onSurfaceVariant,
            selectedLabelStyle: AppTextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: AppTextStyles.labelSmall,
            items: destinations
                .map(
                  (d) => BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Icon(d.icon, size: AppIconSizes.md + 2),
                    ),
                    activeIcon: Container(
                      margin: const EdgeInsets.only(bottom: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xxs + 1,
                      ),
                      decoration: BoxDecoration(
                        gradient: appColors.primaryGradient,
                        borderRadius: AppRadius.roundedFull,
                        boxShadow: appColors.primaryGlow,
                      ),
                      child: Icon(
                        d.activeIcon,
                        size: AppIconSizes.md,
                        color: context.colorScheme.onPrimary,
                      ),
                    ),
                    label: d.label,
                  ),
                )
                .toList(),
          ),
        ),
      );
    }

    if (width < AppBreakpoints.tablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: onTap,
              labelType: NavigationRailLabelType.all,
              backgroundColor: context.colorScheme.surface,
              indicatorColor: context.colorScheme.primaryContainer,
              selectedIconTheme: IconThemeData(
                color: context.colorScheme.primary,
                size: AppIconSizes.lg,
              ),
              unselectedIconTheme: IconThemeData(
                color: context.colorScheme.onSurfaceVariant,
                size: AppIconSizes.lg,
              ),
              selectedLabelTextStyle: AppTextStyles.labelSmall.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelTextStyle: AppTextStyles.labelSmall.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: context.appColors.primaryGradient,
                    borderRadius: AppRadius.roundedLg,
                    boxShadow: context.appColors.primaryGlow,
                  ),
                  child: Icon(
                    Icons.home_repair_service_rounded,
                    color: context.colorScheme.onPrimary,
                    size: AppIconSizes.md,
                  ),
                ),
              ),
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: context.appColors.border,
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    // Desktop / Web persistent sidebar
    final appColors = context.appColors;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 248,
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              border: BorderDirectional(
                end: BorderSide(color: appColors.border),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Header
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        gradient: appColors.heroGradient,
                        borderRadius: AppRadius.roundedXl,
                        boxShadow: appColors.primaryGlow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: appColors.glassGradient,
                              borderRadius: AppRadius.roundedMd,
                              border: Border.all(color: appColors.glassBorder),
                            ),
                            child: Icon(
                              Icons.home_repair_service_rounded,
                              color: context.colorScheme.onPrimary,
                              size: AppIconSizes.md,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: context.colorScheme.onPrimary,
                                  ),
                                ),
                                Text(
                                  roleLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: context.colorScheme.onPrimary
                                        .withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Expanded(
                      child: ListView.separated(
                        itemCount: destinations.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final item = destinations[index];
                          final selected = index == currentIndex;
                          return Material(
                            color: context.colorScheme.surface.withValues(
                              alpha: 0,
                            ),
                            child: InkWell(
                              borderRadius: AppRadius.roundedLg,
                              onTap: () => onTap(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.md,
                                ),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? appColors.primaryGradient
                                      : null,
                                  borderRadius: AppRadius.roundedLg,
                                  boxShadow:
                                      selected ? appColors.primaryGlow : null,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected ? item.activeIcon : item.icon,
                                      size: AppIconSizes.md,
                                      color: selected
                                          ? context.colorScheme.onPrimary
                                          : context
                                              .colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            AppTextStyles.labelLarge.copyWith(
                                          color: selected
                                              ? context.colorScheme.onPrimary
                                              : context.colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Centers content cleanly up to [maxWidth] while filling full width on mobile.
class ResponsivePageContainer extends StatelessWidget {
  const ResponsivePageContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxWebWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Renders [items] as a 1-column list on mobile or equal-height multi-column rows
/// on tablet/web without clipping variable-height cards.
class ResponsiveRowGrid extends StatelessWidget {
  const ResponsiveRowGrid({
    super.key,
    required this.items,
    this.maxColumns = 3,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
  });

  final List<Widget> items;
  final int maxColumns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppBreakpoints.gridColumns(
          constraints.maxWidth,
          maxColumns: maxColumns,
        );
        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < items.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var col = 0; col < columns; col++) {
            final idx = i + col;
            if (col > 0) {
              rowChildren.add(SizedBox(width: spacing));
            }
            if (idx < items.length) {
              rowChildren.add(Expanded(child: items[idx]));
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
          if (i + columns < items.length) {
            rows.add(SizedBox(height: runSpacing));
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
