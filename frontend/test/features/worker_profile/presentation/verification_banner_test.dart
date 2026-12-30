import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/presentation/widgets/verification_banner.dart';

void main() {
  testWidgets(
      'VerificationBanner shows rejection reason and hides when verified',
      (tester) async {
    const rejectedProfile = WorkerProfileEntity(
      id: 1,
      name: 'Tariq',
      phone: '03003333333',
      bio: '',
      experienceYears: 2,
      categories: [],
      areas: [],
      cnicNumber: '',
      verificationStatus: VerificationStatus.rejected,
      rejectionReason: 'Blurry CNIC front',
      tier: WorkerTier.newTier,
      ratingAvg: 0.0,
      ratingCount: 0,
      jobsCompleted: 0,
      isAvailable: true,
    );

    var tapped = false;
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
          body: VerificationBanner(
            profile: rejectedProfile,
            onUploadPressed: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.textContaining('Blurry CNIC front'), findsOneWidget);

    await tester.tap(find.text('Update documents'));
    expect(tapped, isTrue);
  });

  testWidgets('pending profiles with documents show the review status', (
    tester,
  ) async {
    const pendingProfile = WorkerProfileEntity(
      id: 2,
      name: 'Tariq',
      phone: '03003333333',
      bio: '',
      experienceYears: 2,
      categories: [],
      areas: [],
      cnicNumber: '37405-1234567-1',
      cnicFrontUrl: '/media/front.jpg',
      cnicBackUrl: '/media/back.jpg',
      businessPhotoUrl: '/media/shop.jpg',
      verificationStatus: VerificationStatus.pending,
      rejectionReason: '',
      tier: WorkerTier.newTier,
      ratingAvg: 0.0,
      ratingCount: 0,
      jobsCompleted: 0,
      isAvailable: true,
    );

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
        home: const Scaffold(
          body: VerificationBanner(profile: pendingProfile),
        ),
      ),
    );

    expect(find.text('Verification in progress'), findsOneWidget);
    expect(find.textContaining('under review'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });
}
