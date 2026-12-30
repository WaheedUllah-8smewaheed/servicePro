import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/l10n/app_localizations.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/jobs/domain/entities/accepted_worker_entity.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/domain/entities/job_image_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';
import 'package:mobile/features/payments/domain/repositories/payments_repository.dart';
import 'package:mobile/features/payments/presentation/pages/payment_page.dart';
import 'package:mobile/features/payments/presentation/providers/payments_providers.dart';
import 'package:mocktail/mocktail.dart';

class _MockPaymentsRepository extends Mock implements PaymentsRepository {}

void main() {
  final job = JobEntity(
    id: 1,
    customerName: 'Ali',
    category: const CategoryEntity(
      id: 1,
      name: 'Plumber',
      nameUr: 'پلمبر',
      slug: 'plumber',
      isActive: true,
    ),
    area: const AreaEntity(
      id: 1,
      city: 'Islamabad',
      name: 'F-7',
      isActive: true,
    ),
    title: 'Fix tap',
    description: 'Repair the leaking kitchen tap',
    addressText: 'House 1, F-7',
    preferredTime: '',
    status: JobStatus.accepted,
    offersCount: 1,
    acceptedWorker: const AcceptedWorkerEntity(
      workerId: 2,
      name: 'Tariq',
      tier: 'verified',
      ratingAvg: 4.8,
      ratingCount: 12,
      agreedPrice: 1500,
      etaText: '30 mins',
    ),
    images: <JobImageEntity>[],
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );

  testWidgets('customer can start a wallet payment for the accepted offer',
      (tester) async {
    final repository = _MockPaymentsRepository();
    const payment = PaymentEntity(
      id: 'payment-id',
      jobId: 1,
      amount: 1500,
      workerPayout: 1455,
      method: 'easypaisa',
      methodDisplay: 'Easypaisa',
      status: 'awaiting_approval',
      statusDisplay: 'Awaiting Approval',
      referenceCode: 'SP-ABC123',
      cashCustomerConfirmed: false,
      cashWorkerConfirmed: false,
    );
    when(
      () => repository.initiatePayment(
        jobId: 1,
        method: 'easypaisa',
        payerMobile: '03001234567',
      ),
    ).thenAnswer((_) async => const Success(payment));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          jobDetailProvider(1).overrideWith((_) async => job),
          jobPaymentProvider(1).overrideWith((_) async => null),
          paymentMethodsProvider.overrideWith(
            (_) async => const [
              PaymentMethodEntity(
                code: 'easypaisa',
                name: 'Easypaisa',
                type: 'wallet',
                enabled: true,
                helperText: 'Test wallet',
              ),
            ],
          ),
          paymentsRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppConfig.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PaymentPage(jobId: 1),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Easypaisa'), findsOneWidget);
    expect(find.text('Rs. 1,500'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '03001234567');
    await tester.ensureVisible(find.text('Continue to Payment'));
    await tester.tap(find.text('Continue to Payment'));
    await tester.pumpAndSettle();

    verify(
      () => repository.initiatePayment(
        jobId: 1,
        method: 'easypaisa',
        payerMobile: '03001234567',
      ),
    ).called(1);
  });
}
