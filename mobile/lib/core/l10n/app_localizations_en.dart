// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Kasib';

  @override
  String get tagline => 'Home Services Marketplace';

  @override
  String get authEmailSignInTitle => 'Welcome to Kasib';

  @override
  String get authLoginWithEmailSubtitle =>
      'Sign in with your email and password';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authEmailRequired => 'Email address is required';

  @override
  String get authPasswordRequired => 'Password is required';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters';

  @override
  String get authConfirmPasswordMismatch => 'Passwords do not match';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authSignUpButton => 'Create account';

  @override
  String get authNoAccountPrompt => 'New to Kasib? Create an account';

  @override
  String get authAlreadyAccountPrompt => 'Already have an account? Sign in';

  @override
  String get authCreateAccountTitle => 'Create your Kasib account';

  @override
  String get authCreateAccountSubtitle =>
      'Sign up with your email and a secure password';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClose => 'Close';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSelect => 'Select';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonOptional => 'Optional';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleWorker => 'Worker';

  @override
  String get authLoginTitle => 'Enter your mobile number';

  @override
  String get authLoginSubtitle =>
      'We will send you a 6-digit verification code';

  @override
  String get authPhoneLabel => 'Mobile Number';

  @override
  String get authPhoneHint => '03001234567';

  @override
  String get authPhoneInvalid =>
      'Please enter a valid Pakistani mobile number (e.g. 03001234567)';

  @override
  String get authSendOtp => 'Send Code';

  @override
  String get authVerifyTitle => 'Verification Code';

  @override
  String authVerifySubtitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get authOtpHint => '123456';

  @override
  String get authVerify => 'Verify & Continue';

  @override
  String get authResendOtp => 'Resend Code';

  @override
  String get authRegisterTitle => 'Complete your profile';

  @override
  String get authRegisterSubtitle =>
      'Tell us your name and how you want to use Kasib';

  @override
  String get authNameLabel => 'Full Name';

  @override
  String get authNameHint => 'e.g. Ali Ahmed';

  @override
  String get authNameRequired => 'Please enter your name';

  @override
  String get authSelectRole => 'I want to';

  @override
  String get authRoleCustomerDesc =>
      'Find reliable plumbers, electricians & technicians for home repairs';

  @override
  String get authRoleWorkerDesc =>
      'Provide services, bid on local jobs & earn income';

  @override
  String get navHome => 'Home';

  @override
  String get navMyJobs => 'My Jobs';

  @override
  String get navJobFeed => 'Job Feed';

  @override
  String get navMyOffers => 'My Offers';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navProfile => 'Profile';

  @override
  String get statusPosted => 'Posted';

  @override
  String get statusOffersReceived => 'Offers Received';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusDisputed => 'Disputed';

  @override
  String get homePostJobBannerTitle => 'Need a repair done?';

  @override
  String get homePostJobBannerSubtitle =>
      'Post your job in 2 minutes and receive bids from verified local professionals';

  @override
  String get homePostJobBtn => 'Post a Job';

  @override
  String get homeCategories => 'Popular Services';

  @override
  String get homeRecentJobs => 'Your Recent Jobs';

  @override
  String get homeViewAll => 'View all';

  @override
  String get jobCreateTitle => 'Post a New Job';

  @override
  String get jobTitleLabel => 'What do you need help with?';

  @override
  String get jobTitleHint => 'e.g. Fix leaking kitchen water tap';

  @override
  String get jobCategoryLabel => 'Service Category';

  @override
  String get jobCategorySelect => 'Select Category';

  @override
  String get jobAreaLabel => 'Area / Sector';

  @override
  String get jobAreaSelect => 'Select Area';

  @override
  String get jobAddressLabel => 'Detailed Address';

  @override
  String get jobAddressHint => 'House number, street, sector/block';

  @override
  String get jobPreferredTimeLabel => 'When do you need this done?';

  @override
  String get jobPreferredTimeHint =>
      'e.g. Today around 4:00 PM or Tomorrow morning';

  @override
  String get jobBudgetMinLabel => 'Min Budget (PKR)';

  @override
  String get jobBudgetMaxLabel => 'Max Budget (PKR)';

  @override
  String get jobDescriptionLabel => 'Problem Description';

  @override
  String get jobDescriptionHint =>
      'Describe the issue and what tools or parts might be needed...';

  @override
  String get jobPhotosLabel => 'Photos (Optional, up to 5)';

  @override
  String get jobPhotosHint =>
      'Add clear photos to get more accurate price offers';

  @override
  String get jobPostBtn => 'Submit Job Request';

  @override
  String get jobPostingSuccess => 'Job posted successfully!';

  @override
  String get jobDetailTitle => 'Job Details';

  @override
  String get jobCancelBtn => 'Cancel Job';

  @override
  String get jobCancelConfirmTitle => 'Cancel this job?';

  @override
  String get jobCancelConfirmMessage =>
      'Are you sure you want to cancel this job? This cannot be undone.';

  @override
  String get jobStartBtn => 'Start Job';

  @override
  String get jobCompleteBtn => 'Confirm Job Completion';

  @override
  String get jobCompleteConfirmTitle => 'Confirm Completion?';

  @override
  String get jobCompleteConfirmMessage =>
      'Has the work been completed to your satisfaction?';

  @override
  String get jobRateWorkerBtn => 'Rate & Review Worker';

  @override
  String get jobStartedSuccess => 'Job started! Status is now In Progress.';

  @override
  String get jobCompletedSuccess => 'Job marked as completed!';

  @override
  String get jobYourReviewLabel => 'Your Review';

  @override
  String get jobContactWorker => 'Contact Worker';

  @override
  String get jobContactCustomer => 'Contact Customer';

  @override
  String jobOffersCount(int count) {
    return '$count Offers Received';
  }

  @override
  String get jobNoOffersYet =>
      'No offers received yet. Verified workers are being notified.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get myJobsTabActive => 'Active';

  @override
  String get myJobsTabCompleted => 'Completed';

  @override
  String get myJobsTabCancelled => 'Cancelled';

  @override
  String get myJobsEmptyActive => 'No active jobs';

  @override
  String get myJobsEmptyCompleted => 'No completed jobs yet';

  @override
  String get myJobsEmptyCancelled => 'No cancelled jobs';

  @override
  String get jobCityLabel => 'City';

  @override
  String get jobCityAll => 'All Cities';

  @override
  String jobUploadingProgress(int percent) {
    return 'Uploading... $percent%';
  }

  @override
  String get jobCancelledSuccess => 'Job cancelled successfully.';

  @override
  String get offerSendTitle => 'Send Price Offer';

  @override
  String get offerPriceLabel => 'Your Offer (PKR)';

  @override
  String get offerPriceHint => 'e.g. 1500';

  @override
  String get offerEtaLabel => 'When can you arrive?';

  @override
  String get offerEtaHint => 'e.g. 30 mins, 1 hour';

  @override
  String get offerMessageLabel => 'Message to Customer';

  @override
  String get offerMessageHint =>
      'Briefly state your experience or tools you bring...';

  @override
  String offerBidFeeNotice(String fee) {
    return 'Submitting this offer costs $fee bid credits from your wallet.';
  }

  @override
  String offerCurrentBalance(String balance) {
    return 'Current Wallet Balance: $balance credits';
  }

  @override
  String get offerSubmitBtn => 'Submit Offer';

  @override
  String get offerAcceptBtn => 'Accept Offer';

  @override
  String get offerWithdrawBtn => 'Withdraw Offer';

  @override
  String get offerAcceptConfirmTitle => 'Accept this Offer?';

  @override
  String offerAcceptConfirmMessage(String workerName, String price) {
    return 'You are accepting $workerName\'s offer of $price. Other offers will be declined and direct contact details will be shared.';
  }

  @override
  String get offerStatusPending => 'Pending';

  @override
  String get offerStatusAccepted => 'Accepted';

  @override
  String get offerStatusRejected => 'Rejected';

  @override
  String get offerStatusWithdrawn => 'Withdrawn';

  @override
  String get offerSubmittedSuccess => 'Offer submitted successfully!';

  @override
  String get offerAcceptedSuccess =>
      'Offer accepted! You can now contact the worker.';

  @override
  String get offerWithdrawnSuccess => 'Offer withdrawn.';

  @override
  String get offerSortPrice => 'Lowest Price';

  @override
  String get offerSortRating => 'Highest Rating';

  @override
  String get offerEmptyMine => 'You haven\'t submitted any offers yet.';

  @override
  String get offerDetailTitle => 'Offer Details';

  @override
  String get offerProposedPriceLabel => 'Offered Price';

  @override
  String get offerEstimatedArrivalLabel => 'Estimated Arrival';

  @override
  String get offerSubmittedAtLabel => 'Submitted';

  @override
  String get offerMessageDetailsLabel => 'Worker Message';

  @override
  String get offerNoMessage => 'No additional message provided.';

  @override
  String get offerViewWorkerProfile => 'View Worker Profile';

  @override
  String get workerVerificationTitle => 'Verification Required';

  @override
  String get workerVerificationPending =>
      'Your profile verification documents are under review by our admin team.';

  @override
  String workerVerificationRejected(String reason) {
    return 'Verification was rejected: $reason';
  }

  @override
  String get workerVerificationPrompt =>
      'Upload your CNIC and selfie to start bidding on jobs.';

  @override
  String get workerUploadDocsBtn => 'Upload Verification Documents';

  @override
  String get workerCnicFront => 'CNIC Front Photo';

  @override
  String get workerCnicBack => 'CNIC Back Photo';

  @override
  String get workerSelfie => 'Your Selfie Photo';

  @override
  String get workerCnicNumber => 'CNIC Number (13 digits)';

  @override
  String get workerBio => 'About you / Experience';

  @override
  String get workerYearsExp => 'Years of experience';

  @override
  String get workerBadgeVerified => 'Verified Worker';

  @override
  String get workerProfileTitle => 'Worker Profile & Verification';

  @override
  String get workerProfilePhoto => 'Profile Photo';

  @override
  String get workerCategoriesLabel => 'Your Service Categories';

  @override
  String get workerAreasLabel => 'Service Areas';

  @override
  String get workerAvailableToggle => 'Available for new jobs';

  @override
  String get workerProfileSaved => 'Profile & verification documents updated!';

  @override
  String get workerFeedLockedTitle => 'Account Verification Required';

  @override
  String get workerFeedLockedSubtitle =>
      'Upload your CNIC and selfie so our team can verify your account and unlock the job feed.';

  @override
  String get workerFeedEmpty =>
      'No matching open jobs in your selected areas right now.';

  @override
  String get workerFilterAll => 'All';

  @override
  String get workerTierNew => 'New';

  @override
  String get workerTierVerified => 'Verified';

  @override
  String get workerTierTopRated => 'Top Rated';

  @override
  String get workerTierPro => 'Pro';

  @override
  String workerJobsCompletedLabel(int count) {
    return '$count Jobs Completed';
  }

  @override
  String workerExperienceYearsLabel(int years) {
    return '$years yrs experience';
  }

  @override
  String get walletTitle => 'My Wallet';

  @override
  String get walletBalance => 'Available Credits';

  @override
  String get walletTransactions => 'Transaction History';

  @override
  String get walletNoTransactions => 'No transactions yet.';

  @override
  String get walletTopUpHint => 'Add credits by bank transfer or Raast.';

  @override
  String get walletAddCredits => 'Top up wallet';

  @override
  String get walletTopUpTitle => 'Top up wallet';

  @override
  String get walletTopUpInstructions =>
      'Transfer the amount to a Kasib account, then submit the transaction ID and receipt for admin approval. Approved payments first clear any negative balance; remaining funds become wallet credits.';

  @override
  String get walletTopUpAccount => 'Bank or Raast account';

  @override
  String get walletTopUpAccountInfo => 'Transfer to this account';

  @override
  String get walletTopUpTxnIdLabel => 'Transfer transaction ID';

  @override
  String get walletTopUpAmount => 'Amount (PKR)';

  @override
  String get walletTopUpAmountInvalid => 'Enter an amount greater than zero.';

  @override
  String get walletTopUpTxnRequired => 'Enter the transfer transaction ID.';

  @override
  String get walletTopUpChooseProof => 'Choose transfer receipt';

  @override
  String get walletTopUpProofRequired =>
      'Choose an image of your transfer receipt.';

  @override
  String get walletTopUpSubmit => 'Submit top-up request';

  @override
  String get walletTopUpSubmitted => 'Top-up request submitted for review.';

  @override
  String get walletTopUpNoAccounts =>
      'No bank or Raast accounts are currently available. Please contact support.';

  @override
  String get walletTopUpHistory => 'Top-up requests';

  @override
  String get walletTopUpNoRequests =>
      'You have not submitted any top-up requests.';

  @override
  String get walletTopUpReviewNote => 'Review note';

  @override
  String get walletTopUpPending => 'Pending review';

  @override
  String get walletTopUpApproved => 'Approved';

  @override
  String get walletTopUpRejected => 'Rejected';

  @override
  String walletCreditsUnit(String amount) {
    return '$amount credits';
  }

  @override
  String get reviewTitle => 'Rate & Review';

  @override
  String get reviewRatingPrompt => 'How was your experience?';

  @override
  String get reviewCommentLabel => 'Write a comment (optional)';

  @override
  String get reviewCommentHint =>
      'Was the worker punctual, skilled, and courteous?';

  @override
  String get reviewSubmitSuccess =>
      'Thank you! Your review has been submitted.';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Appearance';

  @override
  String get profileThemeSystem => 'System Default';

  @override
  String get profileThemeLight => 'Light Mode';

  @override
  String get profileThemeDark => 'Dark Mode';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get profileLogoutConfirm => 'Are you sure you want to log out?';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'No internet connection. Please check your network.';

  @override
  String get errorInsufficientCredits =>
      'Insufficient wallet credits. Please top up your wallet to bid on jobs.';

  @override
  String get emptyNoData => 'No items to show.';
}
