import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_motion.dart';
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
import 'package:mobile/features/payments/presentation/pages/payment_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:mobile/features/worker_profile/presentation/pages/worker_public_profile_page.dart';
import 'package:mobile/features/worker_profile/presentation/pages/worker_verification_page.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

CustomTransitionPage<void> _buildAnimatedPage({
  required GoRouterState state,
  required Widget child,
  bool subtle = false,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: subtle ? AppMotion.fast : AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.shouldReduceMotion(context)) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.standard,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(0, subtle ? 0.015 : 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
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
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          subtle: true,
          child: const SplashPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.demo,
        name: 'demo',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const ThemeDemoPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.authLogin,
        name: 'authLogin',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const EmailLoginPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.authSignUp,
        name: 'authSignUp',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const EmailSignUpPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.authPhone,
        name: 'authPhone',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const PhoneEntryPage(),
        ),
      ),
      GoRoute(
        path: RouteNames.authOtp,
        name: 'authOtp',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] as String? ?? '';
          final devOtp = extra?['devOtp'] as String?;
          return _buildAnimatedPage(
            state: state,
            child: OtpVerifyPage(phone: phone, devOtp: devOtp),
          );
        },
      ),
      GoRoute(
        path: RouteNames.authRegister,
        name: 'authRegister',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const CompleteProfilePage(),
        ),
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
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const CustomerHomePage(),
            ),
          ),
          GoRoute(
            path: RouteNames.customerJobs,
            name: 'customerJobs',
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const MyJobsPage(),
            ),
          ),
          GoRoute(
            path: RouteNames.customerProfile,
            name: 'customerProfile',
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const ProfilePage(),
            ),
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.customerCreateJob,
        name: 'customerCreateJob',
        pageBuilder: (context, state) {
          final categoryId = state.extra is int ? state.extra as int : null;
          return _buildAnimatedPage(
            state: state,
            child: CreateJobPage(initialCategoryId: categoryId),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.customerJobDetail,
        name: 'customerJobDetail',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildAnimatedPage(
            state: state,
            child: CustomerJobDetailPage(jobId: id),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.customerJobPayment,
        name: 'customerJobPayment',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildAnimatedPage(
            state: state,
            child: PaymentPage(jobId: id),
          );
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
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const WorkerFeedPage(),
            ),
          ),
          GoRoute(
            path: RouteNames.workerOffers,
            name: 'workerOffers',
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const MyOffersPage(),
            ),
          ),
          GoRoute(
            path: RouteNames.workerWallet,
            name: 'workerWallet',
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const WalletPage(),
            ),
          ),
          GoRoute(
            path: RouteNames.workerProfile,
            name: 'workerProfile',
            pageBuilder: (context, state) => _buildAnimatedPage(
              state: state,
              subtle: true,
              child: const ProfilePage(),
            ),
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerJobDetail,
        name: 'workerJobDetail',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildAnimatedPage(
            state: state,
            child: WorkerJobDetailPage(jobId: id),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerWalletTopUp,
        name: 'workerWalletTopUp',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const WalletTopUpPage(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerVerification,
        name: 'workerVerification',
        pageBuilder: (context, state) => _buildAnimatedPage(
          state: state,
          child: const WorkerVerificationPage(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: RouteNames.workerPublicProfile,
        name: 'workerPublicProfile',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildAnimatedPage(
            state: state,
            child: WorkerPublicProfilePage(workerId: id),
          );
        },
      ),
    ],
  );
});
