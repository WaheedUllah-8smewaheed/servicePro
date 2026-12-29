abstract final class RouteNames {
  static const String splash = '/';
  static const String demo = '/demo';

  // Auth
  static const String authLogin = '/auth/login';
  static const String authSignUp = '/auth/signup';
  static const String authPhone = '/auth/phone';
  static const String authOtp = '/auth/otp';
  static const String authRegister = '/auth/register';

  // Customer Routes
  static const String customerHome = '/customer/home';
  static const String customerJobs = '/customer/jobs';
  static const String customerCreateJob = '/customer/create-job';
  static const String customerJobDetail = '/customer/jobs/:id';
  static const String customerJobPayment = '/customer/jobs/:id/payment';
  static const String customerProfile = '/customer/profile';

  // Worker Routes
  static const String workerFeed = '/worker/feed';
  static const String workerJobDetail = '/worker/jobs/:id';
  static const String workerOffers = '/worker/offers';
  static const String workerWallet = '/worker/wallet';
  static const String workerWalletTopUp = '/worker/wallet/top-up';
  static const String workerProfile = '/worker/profile';
  static const String workerVerification = '/worker/verification';
  static const String workerPublicProfile = '/workers/:id';
}
