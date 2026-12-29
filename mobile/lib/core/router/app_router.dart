import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:mobile/features/auth/presentation/pages/email_login_page.dart';
import 'package:mobile/features/auth/presentation/pages/email_sign_up_page.dart';
import 'package:mobile/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:mobile/features/auth/presentation/pages/phone_entry_page.dart';
import 'package:mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:mobile/features/home/presentation/pages/customer_shell_page.dart';
import 'package:mobile/features/home/presentation/pages/theme_demo_page.dart';
import 'package:mobile/features/home/presentation/pages/worker_shell_page.dart';
import 'package:mobile/features/jobs/presentation/pages/create_job_page.dart';
import 'package:mobile/features/jobs/presentation/pages/customer_home_page.dart';
import 'package:mobile/features/jobs/presentation/pages/customer_job_detail_page.dart';
import 'package:mobile/features/jobs/presentation/pages/my_jobs_page.dart';
import 'package:mobile/features/jobs/presentation/pages/worker_feed_page.dart';
import 'package:mobile/features/jobs/presentation/pages/worker_job_detail_page.dart';
import 'package:mobile/features/offers/presentation/pages/my_offers_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:mobile/features/worker_profile/presentation/pages/worker_public_profile_page.dart';
import 'package:mobile/features/worker_profile/presentation/pages/worker_verification_page.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final customerShellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'customerShell');
  final workerShellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'workerShell');

  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<AuthState>(authStateProvider, (_, __) {
    refreshNotifier.refresh();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      return AuthGuard.redirect(context, state.matchedLocation, authState);
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.demo,
        name: 'demo',
        builder: (context, state) => const ThemeDemoPage(),
      ),
      GoRoute(
        path: RouteNames.authLogin,
        name: 'authLogin',
        builder: (context, state) => const EmailLoginPage(),
      ),
      GoRoute(
        path: RouteNames.authSignUp,
        name: 'authSignUp',
        builder: (context, state) => const EmailSignUpPage(),
      ),
      GoRoute(
        path: RouteNames.authPhone,
        name: 'authPhone',
        builder: (context, state) => const PhoneEntryPage(),
      ),
      GoRoute(
        path: RouteNames.authOtp,
        name: 'authOtp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] as String? ?? '';
          final devOtp = extra?['devOtp'] as String?;
          return OtpVerifyPage(phone: phone, devOtp: devOtp);
        },
      ),
      GoRoute(
        path: RouteNames.authRegister,
        name: 'authRegister',
        builder: (context, state) => const CompleteProfilePage(),
      ),

      // Customer ShellRoute (Home, My Jobs, Profile)
      ShellRoute(
        navigatorKey: customerShellNavigatorKey,
        builder: (context, state, child) => CustomerShellPage(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: RouteNames.customerHome,
            name: 'customerHome',
            builder: (context, state) => const CustomerHomePage(),
          ),
          GoRoute(
            path: RouteNames.customerJobs,
            name: 'customerJobs',
            builder: (context, state) => const MyJobsPage(),
          ),
          GoRoute(
            path: RouteNames.customerProfile,
            name: 'customerProfile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.customerCreateJob,
        name: 'customerCreateJob',
        builder: (context, state) {
          final categoryId = state.extra is int ? state.extra as int : null;
          return CreateJobPage(initialCategoryId: categoryId);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.customerJobDetail,
        name: 'customerJobDetail',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return CustomerJobDetailPage(jobId: id);
        },
      ),

      // Worker ShellRoute (Feed, My Offers, Wallet, Profile)
      ShellRoute(
        navigatorKey: workerShellNavigatorKey,
        builder: (context, state, child) => WorkerShellPage(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: RouteNames.workerFeed,
            name: 'workerFeed',
            builder: (context, state) => const WorkerFeedPage(),
          ),
          GoRoute(
            path: RouteNames.workerOffers,
            name: 'workerOffers',
            builder: (context, state) => const MyOffersPage(),
          ),
          GoRoute(
            path: RouteNames.workerWallet,
            name: 'workerWallet',
            builder: (context, state) => const WalletPage(),
          ),
          GoRoute(
            path: RouteNames.workerProfile,
            name: 'workerProfile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerJobDetail,
        name: 'workerJobDetail',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return WorkerJobDetailPage(jobId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerWalletTopUp,
        name: 'workerWalletTopUp',
        builder: (context, state) => const WalletTopUpPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerVerification,
        name: 'workerVerification',
        builder: (context, state) => const WorkerVerificationPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerPublicProfile,
        name: 'workerPublicProfile',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return WorkerPublicProfilePage(workerId: id);
        },
      ),
    ],
  );
});
