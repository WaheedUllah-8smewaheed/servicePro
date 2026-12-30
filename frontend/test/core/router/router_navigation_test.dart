import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';

class _TestAuthNotifier extends AuthNotifier {
  _TestAuthNotifier(this._initial);
  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _FakeMyJobsController extends MyJobsController {
  _FakeMyJobsController(this._jobs);
  final List<JobEntity> _jobs;

  @override
  Future<PaginatedJobsState> build() async => PaginatedJobsState(
        jobs: _jobs,
        currentPage: 1,
        hasNext: false,
      );
}

class _FakeMyOffersController extends MyOffersController {
  _FakeMyOffersController(this._offers);
  final List<MyOfferEntity> _offers;

  @override
  Future<PaginatedMyOffersState> build() async => PaginatedMyOffersState(
        offers: _offers,
        currentPage: 1,
        hasNext: false,
      );
}

void main() {
  const sampleCategory = CategoryEntity(
    id: 1,
    name: 'Plumber',
    nameUr: 'پلمبر',
    slug: 'plumber',
    isActive: true,
  );
  const sampleArea = AreaEntity(
    id: 1,
    city: 'Islamabad',
    name: 'F-7',
    isActive: true,
  );
  final sampleJob = JobEntity(
    id: 1,
    customerName: 'Ali',
    title: 'Fix tap',
    description: 'Tap is leaking',
    addressText: 'House 1, F-7',
    preferredTime: 'Today',
    status: JobStatus.offersReceived,
    category: sampleCategory,
    area: sampleArea,
    offersCount: 1,
    images: const [],
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
  final sampleOffer = OfferEntity(
    id: 10,
    jobId: 1,
    workerId: 2,
    workerName: 'Tariq Plumber',
    workerTier: 'verified',
    workerRatingAvg: 4.8,
    workerRatingCount: 12,
    workerJobsCompleted: 15,
    price: 1500,
    etaText: '30 mins',
    message: 'Can fix right away',
    status: OfferStatus.pending,
    createdAt: DateTime(2026, 1, 1),
  );
  const sampleWorkerProfile = WorkerPublicProfileEntity(
    id: 2,
    workerId: 2,
    name: 'Tariq Plumber',
    bio: 'Experienced plumber',
    experienceYears: 5,
    tier: WorkerTier.verified,
    isAvailable: true,
    isVerified: true,
    ratingAvg: 4.8,
    ratingCount: 12,
    jobsCompleted: 15,
    categories: [sampleCategory],
    areas: [sampleArea],
  );

  testWidgets(
      'Customer can open job detail and view worker public profile from an offer',
      (tester) async {
    const customerAuth = AuthState(
      status: AuthStatus.authenticated,
      role: 'customer',
      userId: 1,
      name: 'Ali',
      phone: '03001111111',
      needsOnboarding: false,
    );

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(() => _TestAuthNotifier(customerAuth)),
          categoriesListProvider.overrideWith((_) async => [sampleCategory]),
          myJobsControllerProvider
              .overrideWith(() => _FakeMyJobsController([sampleJob])),
          jobDetailProvider(1).overrideWith((_) async => sampleJob),
          jobOffersProvider(1).overrideWith((_) async => [sampleOffer]),
          publicWorkerProfileProvider(2)
              .overrideWith((_) async => sampleWorkerProfile),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(
              locale: const Locale('en'),
              supportedLocales: AppConfig.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: router,
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Open customer job detail
    unawaited(router.push('/customer/jobs/1'));
    await tester.pumpAndSettle();

    expect(find.text('Tariq Plumber'), findsOneWidget);

    // Tap on the offer card to open full offer details
    await tester.ensureVisible(find.text('Tariq Plumber'));
    await tester.tap(find.text('Tariq Plumber'));
    await tester.pumpAndSettle();

    expect(find.text('Offer Details'), findsOneWidget);
    expect(find.text('Offered Price'), findsOneWidget);
    expect(find.text('Estimated Arrival'), findsOneWidget);
    expect(find.text('View Worker Profile'), findsOneWidget);

    // Explicitly view worker profile from inside Offer Details
    await tester.ensureVisible(find.text('View Worker Profile'));
    await tester.tap(find.text('View Worker Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Experienced plumber'), findsOneWidget);
  });

  testWidgets('Worker can open job detail when tapping an offer in My Offers',
      (tester) async {
    const workerAuth = AuthState(
      status: AuthStatus.authenticated,
      role: 'worker',
      userId: 2,
      name: 'Tariq',
      phone: '03003333333',
      needsOnboarding: false,
    );
    final myOffer = MyOfferEntity(
      id: 10,
      jobId: 1,
      jobTitle: 'Fix tap',
      jobStatus: JobStatus.offersReceived,
      jobCategory: 'Plumber',
      jobArea: 'F-7',
      customerName: 'Ali',
      price: 1500,
      etaText: '30 mins',
      message: 'Can fix right away',
      status: OfferStatus.pending,
      createdAt: DateTime(2026, 1, 1),
    );

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(() => _TestAuthNotifier(workerAuth)),
          myOffersControllerProvider
              .overrideWith(() => _FakeMyOffersController([myOffer])),
          jobDetailProvider(1).overrideWith((_) async => sampleJob),
          jobOffersProvider(1).overrideWith((_) async => [sampleOffer]),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(
              locale: const Locale('en'),
              supportedLocales: AppConfig.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: router,
            );
          },
        ),
      ),
    );

    await tester.pump();
    router.go('/worker/offers');
    await tester.pumpAndSettle();

    expect(find.text('Fix tap'), findsOneWidget);

    // Tap on the offer tile to open job detail
    await tester.tap(find.text('Fix tap'));
    await tester.pumpAndSettle();

    expect(find.text('Tap is leaking'), findsOneWidget);
  });
}
