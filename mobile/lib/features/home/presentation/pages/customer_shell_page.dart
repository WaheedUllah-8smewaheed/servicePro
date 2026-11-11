import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';

class CustomerShellPage extends StatelessWidget {
  const CustomerShellPage({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  int get _currentIndex {
    if (location.startsWith(RouteNames.customerJobs)) return 1;
    if (location.startsWith(RouteNames.customerProfile)) return 2;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouteNames.customerHome);
      case 1:
        context.go(RouteNames.customerJobs);
      case 2:
        context.go(RouteNames.customerProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveNavigationShell(
      currentIndex: _currentIndex,
      onTap: (index) => _onTap(context, index),
      roleLabel: context.l10n.roleCustomer,
      destinations: [
        AdaptiveDestination(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: context.l10n.navHome,
        ),
        AdaptiveDestination(
          icon: Icons.work_outline_rounded,
          activeIcon: Icons.work_rounded,
          label: context.l10n.navMyJobs,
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
