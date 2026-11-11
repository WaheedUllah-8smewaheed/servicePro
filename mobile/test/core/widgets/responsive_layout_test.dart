import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';

void main() {
  Widget buildShell({required double width}) {
    return MediaQuery(
      data: MediaQueryData(size: Size(width, 900)),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        supportedLocales: AppConfig.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AdaptiveNavigationShell(
          currentIndex: 0,
          onTap: (_) {},
          roleLabel: 'Service Worker',
          destinations: const [
            AdaptiveDestination(
              icon: Icons.work_outline_rounded,
              activeIcon: Icons.work_rounded,
              label: 'Job Feed',
            ),
            AdaptiveDestination(
              icon: Icons.local_offer_outlined,
              activeIcon: Icons.local_offer_rounded,
              label: 'My Offers',
            ),
            AdaptiveDestination(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
            ),
          ],
          child: const ResponsivePageContainer(
            child: SingleChildScrollView(
              child: ResponsiveRowGrid(
                maxColumns: 3,
                items: [
                  Text('Card 1'),
                  Text('Card 2'),
                  Text('Card 3'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
      'AdaptiveNavigationShell switches between BottomNavigationBar, NavigationRail, and Desktop Sidebar',
      (tester) async {
    // Mobile (< 640) -> BottomNavigationBar
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildShell(width: 390));
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    // Tablet (800) -> NavigationRail
    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpWidget(buildShell(width: 800));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    // Desktop / Web (1440) -> Persistent Sidebar with Role Pill & Multi-column RowGrid
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpWidget(buildShell(width: 1440));
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Service Worker'), findsOneWidget);
    expect(find.text('Job Feed'), findsOneWidget);
    expect(find.text('My Offers'), findsOneWidget);
    expect(find.text('Card 1'), findsOneWidget);
    expect(find.text('Card 2'), findsOneWidget);
    expect(find.text('Card 3'), findsOneWidget);
  });
}
