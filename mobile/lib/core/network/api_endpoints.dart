abstract final class ApiEndpoints {
  static const String apiVersion = '/api/v1';

  // Auth
  static const String requestOtp = '$apiVersion/auth/request-otp/';
  static const String verifyOtp = '$apiVersion/auth/verify-otp/';
  static const String refreshToken = '$apiVersion/auth/refresh/';
  static const String me = '$apiVersion/me/';

  // Catalog
  static const String categories = '$apiVersion/categories/';
  static const String areas = '$apiVersion/areas/';

  // Workers
  static const String workerProfileMe = '$apiVersion/workers/me/profile/';
  static String workerPublic(int id) => '$apiVersion/workers/$id/';

  // Jobs
  static const String jobs = '$apiVersion/jobs/';
  static const String myJobs = '$apiVersion/jobs/mine/';
  static const String jobFeed = '$apiVersion/jobs/feed/';
  static String jobDetail(int id) => '$apiVersion/jobs/$id/';
  static String jobCancel(int id) => '$apiVersion/jobs/$id/cancel/';
  static String jobStart(int id) => '$apiVersion/jobs/$id/start/';
  static String jobComplete(int id) => '$apiVersion/jobs/$id/complete/';

  // Offers
  static String jobOffers(int jobId) => '$apiVersion/jobs/$jobId/offers/';
  static String offerAccept(int id) => '$apiVersion/offers/$id/accept/';
  static String offerWithdraw(int id) => '$apiVersion/offers/$id/withdraw/';
  static const String myOffers = '$apiVersion/offers/mine/';

  // Reviews
  static String jobReview(int jobId) => '$apiVersion/jobs/$jobId/review/';

  // Wallet
  static const String wallet = '$apiVersion/wallet/';
}
