import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/presentation/widgets/offer_card.dart';

void main() {
  testWidgets(
      'OfferCard displays worker rating, tier, price, ETA, and triggers accept',
      (tester) async {
    final offer = OfferEntity(
      id: 1,
      jobId: 5,
      workerId: 3,
      workerName: 'Tariq Mehmood',
      workerTier: 'top_rated',
      workerRatingAvg: 4.8,
      workerRatingCount: 15,
      workerJobsCompleted: 20,
      price: 1500,
      etaText: '30 mins',
      message: 'I have all plumbing tools ready.',
      status: OfferStatus.pending,
      createdAt: DateTime(2026, 11, 11),
    );

    var acceptTapped = false;
    var cardTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        supportedLocales: AppConfig.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: OfferCard(
              offer: offer,
              canAccept: true,
              onTap: () => cardTapped = true,
              onAccept: () => acceptTapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tariq Mehmood'), findsOneWidget);
    expect(find.text('TOP_RATED'), findsOneWidget);
    expect(find.text('Rs. 1,500'), findsOneWidget);
    expect(find.text('30 mins'), findsOneWidget);
    expect(find.text('I have all plumbing tools ready.'), findsOneWidget);
    expect(find.text('20 Jobs Completed'), findsOneWidget);
    expect(find.byType(RatingStars), findsOneWidget);

    await tester.tap(find.text('Tariq Mehmood'));
    expect(cardTapped, isTrue);

    await tester.tap(find.text('Accept Offer'));
    expect(acceptTapped, isTrue);
  });
}
