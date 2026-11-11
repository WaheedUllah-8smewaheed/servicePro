import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';

class WorkerShellPage extends StatelessWidget {
  const WorkerShellPage({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  int get _currentIndex {
    if (location.startsWith(RouteNames.workerOffers)) return 1;
    if (location.startsWith(RouteNames.workerWallet)) return 2;
    if (location.startsWith(RouteNames.workerProfile)) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouteNames.workerFeed);
      case 1:
        context.go(RouteNames.workerOffers);
      case 2:
        context.go(RouteNames.workerWallet);
      case 3:
        context.go(RouteNames.workerProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveNavigationShell(
      currentIndex: _currentIndex,
      onTap: (index) => _onTap(context, index),
      roleLabel: context.l10n.roleWorker,
      destinations: [
        AdaptiveDestination(
          icon: Icons.work_outline_rounded,
          activeIcon: Icons.work_rounded,
          label: context.l10n.navJobFeed,
        ),
        AdaptiveDestination(
          icon: Icons.local_offer_outlined,
          activeIcon: Icons.local_offer_rounded,
          label: context.l10n.navMyOffers,
        ),
        AdaptiveDestination(
          icon: Icons.account_balance_wallet_outlined,
          activeIcon: Icons.account_balance_wallet_rounded,
          label: context.l10n.navWallet,
        ),
        AdaptiveDestination(
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          label: context.l10n.navProfile,
        ),
      ],
      child: child,
    );
  }
}
