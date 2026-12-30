import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/service_hero.dart';

void main() {
  for (final width in [320.0, 720.0, 1200.0]) {
    for (final lang in ['en', 'ur']) {
      testWidgets('Service and access panels at $width in $lang',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 1200);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var tapped = false;
        await tester.pumpWidget(MaterialApp(
          theme: lang == 'ur' ? AppTheme.darkTheme : AppTheme.lightTheme,
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(builder: (context) {
            final l = AppLocalizations.of(context)!;
            return Scaffold(
                body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                ServiceHero(
                    label: l.appName,
                    title: l.homePostJobBannerTitle,
                    message: l.homePostJobBannerSubtitle,
                    action: AppButton(
                        text: l.homePostJobBtn,
                        onPressed: () => tapped = true)),
                const SizedBox(
                    width: 120,
                    height: 78,
                    child:
                        TradePhoto(slug: 'cleaner', fallback: Text('unknown'))),
                const SizedBox(
                    width: 120,
                    height: 78,
                    child: TradePhoto(
                        slug: 'new-service', fallback: Text('unknown'))),
                AccessLayout(child: Text(l.authEmailSignInTitle)),
              ]),
            ));
          }),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('unknown'), findsOneWidget);
        expect(find.byType(ProfessionalPhoto),
            findsNWidgets(width >= 900 ? 2 : 1));
        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);
      });
    }
  }
}
