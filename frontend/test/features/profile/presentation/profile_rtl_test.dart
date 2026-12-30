import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/storage/prefs.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/home/presentation/pages/theme_demo_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ProfilePage renders Urdu RTL layout when locale is ur',
      (tester) async {
    SharedPreferences.setMockInitialValues({'app_locale_code': 'ur'});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            // Set authenticated user state
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (ref.read(authStateProvider).status == AuthStatus.initial) {
                ref.read(authStateProvider.notifier).setAuthenticated(
                      role: 'customer',
                      userId: 1,
                      name: 'علی احمد',
                      phone: '03001111111',
                    );
              }
            });

            final locale = ref.watch(localeProvider);
            return MaterialApp(
              locale: locale,
              theme: AppTheme.lightTheme,
              supportedLocales: AppConfig.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const ProfilePage(),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(ProfilePage))),
        TextDirection.rtl);
    expect(find.text('علی احمد'), findsOneWidget);
    expect(find.text('لاگ آؤٹ'), findsOneWidget);
    expect(find.text('تھیم'), findsOneWidget);
  });
}
