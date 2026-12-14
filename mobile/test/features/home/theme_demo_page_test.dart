import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/storage/prefs.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/home/presentation/pages/theme_demo_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ThemeDemoPage renders design system widgets and status chips',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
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
          home: const ThemeDemoPage(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Service Pro'), findsWidgets);
    expect(find.text('Brand & Semantic Colors'), findsOneWidget);
    expect(find.text('Signature Gradients & Glows'), findsOneWidget);
    expect(find.text('Service Category Palette'), findsOneWidget);
    expect(find.text('Plumber'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Posted').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(StatusChip), findsNWidgets(7));
    expect(find.text('Posted'), findsWidgets);
    expect(find.text('Offers Received'), findsOneWidget);
    expect(find.text('Accepted'), findsWidgets);

    final buttonFinder = find.text('Primary Button');
    await tester.scrollUntilVisible(
      buttonFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(buttonFinder, findsOneWidget);
    expect(find.byType(AppButton), findsWidgets);
  });
}
