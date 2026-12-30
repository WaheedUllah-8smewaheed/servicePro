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
  String get welcomeHeadline => 'Skilled hands for every home.';

  @override
  String get welcomeMessage =>
      'Find help nearby or put your skills to work. Agree on a price before the job starts.';

  @override
  String get jobFormTitle => 'Tell workers what you need';

  @override
  String get jobFormHint =>
      'Add the location, timing and a clear description so workers can quote a price.';

  @override
  String jobProgress(int count) {
    return '$count of 4 sections complete';
  }

  @override
  String get jobPreview => 'Job preview';

  @override
  String get jobPreviewTitle => 'Add a short job title';

  @override
  String get jobPreviewLocation => 'Choose a city and area';

  @override
  String get jobFlexible => 'Flexible';

  @override
  String get jobOpenBudget => 'Open to offers';

  @override
  String get jobTimingBudget => 'Timing and budget';

  @override
  String get jobAfterPost =>
      'Once you post, verified workers in your area can send you offers.';

  @override
  String get workerFeedHeading => 'Jobs that match your skills';

  @override
  String get tagline => 'Local help for your home';

  @override
  String get authEmailSignInTitle => 'Sign in to Kasib';

  @override
  String get authLoginWithEmailSubtitle =>
      'Pick up where you left off with your jobs and offers.';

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
      'Choose how you’ll use Kasib, then enter your details.';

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
    return 'Enter the six-digit code for $phone.';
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
      'Tell us your name and whether you want to hire or find work.';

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
      'Post a job and compare offers from local workers.';

  @override
  String get authRoleWorkerDesc =>
      'Find nearby jobs and send customers your price.';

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
  String get homePostJobBannerTitle => 'What needs fixing at home?';

  @override
  String get homePostJobBannerSubtitle =>
      'Describe the job, compare local offers and choose who to hire.';

  @override
  String get homePostJobBtn => 'Post a job';

  @override
  String get homeCategories => 'Choose a service';

  @override
  String get homeRecentJobs => 'Your recent jobs';

  @override
  String get homeViewAll => 'View all';

  @override
  String get jobCreateTitle => 'Post a New Job';

  @override
  String get jobTitleLabel => 'What do you need help with?';

  @override
  String get jobTitleHint => 'For example, fix the leaking tap in my kitchen';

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
      'What’s wrong, where is it, and when did it start?';

  @override
  String get jobPhotosLabel => 'Photos (Optional, up to 5)';

  @override
  String get jobPhotosHint =>
      'Show the problem up close and include a wider view of the area.';

  @override
  String get jobPostBtn => 'Submit Job Request';

  @override
  String get jobPostingSuccess => 'Job posted. Check My Jobs for offers.';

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
  String get jobCompleteConfirmTitle => 'Is the work finished?';

  @override
  String get jobCompleteConfirmMessage =>
      'Check the work before confirming. This step can release payment to the worker.';

  @override
  String get jobRateWorkerBtn => 'Rate & Review Worker';

  @override
  String get jobStartedSuccess => 'Work has started.';

  @override
  String get jobCompletedSuccess =>
      'Job complete. You can now rate the worker.';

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
      'No offers yet. You can compare prices here when workers respond.';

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
      'Mention what your price includes and when you can start.';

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
  String get offerSubmittedSuccess =>
      'Offer sent. Track the response in My Offers.';

  @override
  String get offerAcceptedSuccess =>
      'Offer accepted! Choose a payment method before work starts.';

  @override
  String get offerWithdrawnSuccess => 'Offer withdrawn.';

  @override
  String get offerSortPrice => 'Lowest Price';

  @override
  String get offerSortRating => 'Highest Rating';

  @override
  String get offerEmptyMine =>
      'Send a price from the job feed to see your offers here.';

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
  String get workerVerificationTitle => 'Worker verification';

  @override
  String get workerVerificationInProgressTitle => 'Verification in progress';

  @override
  String get workerVerificationPending =>
      'Your documents are under review. Once approved, you’ll see jobs in your service areas.';

  @override
  String workerVerificationRejected(String reason) {
    return 'Verification was rejected: $reason';
  }

  @override
  String get workerVerificationPrompt =>
      'Enter your 13-digit CNIC. Add clear photos of both sides and a photo of your business.';

  @override
  String get workerVerificationSubmitted =>
      'Your profile and documents were submitted for verification.';

  @override
  String get workerVerificationDocumentsRequired =>
      'Upload both CNIC sides and a business photo to submit verification.';

  @override
  String get workerCompleteProfileBtn => 'Complete Profile';

  @override
  String get workerViewVerificationStatus => 'View verification status';

  @override
  String get workerUpdateDocumentsBtn => 'Update documents';

  @override
  String get workerCnicNumber => 'CNIC Number (13 digits)';

  @override
  String get workerCnicFront => 'CNIC Front Photo';

  @override
  String get workerCnicBack => 'CNIC Back Photo';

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
  String get workerBusinessPhoto => 'Business photo (public)';

  @override
  String get workerCategoriesLabel => 'Your Service Categories';

  @override
  String get workerAreasLabel => 'Service Areas';

  @override
  String get workerAvailableToggle => 'Available for new jobs';

  @override
  String get workerProfileSaved => 'Your profile is up to date.';

  @override
  String get workerFeedLockedTitle => 'Get ready to send offers';

  @override
  String get workerFeedLockedSubtitle =>
      'Submit your CNIC and business photo for review. You can send offers after approval.';

  @override
  String get workerFeedEmpty =>
      'No matching jobs right now. Try another service or area.';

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
  String get walletNoTransactions =>
      'Top-ups and bid charges will appear here.';

  @override
  String get walletTopUpHint =>
      'Use bank transfer or Raast to add bidding credits.';

  @override
  String get walletAddCredits => 'Top up wallet';

  @override
  String get walletTopUpTitle => 'Top up wallet';

  @override
  String get walletTopUpInstructions =>
      'Transfer the amount once. Upload the receipt and enter the transaction ID so we can verify it.';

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
  String get walletTopUpSubmitted =>
      'Receipt submitted. Your balance will update after approval.';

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
  String get paymentTitle => 'Job payment';

  @override
  String get paymentPayWorkerBtn => 'Choose Payment Method';

  @override
  String get paymentStatusTitle => 'Payment Status';

  @override
  String get paymentAmount => 'Agreed amount';

  @override
  String get paymentWorkerPayoutLabel => 'Worker payout after fee';

  @override
  String get paymentChooseMethod => 'How would you like to pay?';

  @override
  String get paymentSecureNote =>
      'For digital payments, confirm completion only after you’ve checked the work. This releases the payment to the worker.';

  @override
  String get paymentMobileLabel => 'Wallet mobile number';

  @override
  String get paymentMobileRequired =>
      'Enter the mobile number for this wallet payment.';

  @override
  String get paymentInitiateBtn => 'Continue to Payment';

  @override
  String get paymentRefreshBtn => 'Refresh Payment Status';

  @override
  String get paymentReferenceLabel => 'Payment reference';

  @override
  String get paymentCashInstructions =>
      'Pay the worker directly in cash when the work is complete. The worker must also confirm receiving the cash.';

  @override
  String get paymentCashCustomerConfirmed => 'You confirmed cash payment.';

  @override
  String get paymentCashWorkerWaiting =>
      'Waiting for the worker to confirm cash receipt.';

  @override
  String get paymentCashWorkerConfirmed => 'The worker confirmed cash receipt.';

  @override
  String get paymentProofHeading => 'Transfer proof';

  @override
  String get paymentTransferTxnIdLabel => 'Bank transaction ID';

  @override
  String get paymentChooseProofBtn => 'Choose transfer receipt';

  @override
  String get paymentSubmitProofBtn => 'Submit Transfer Proof';

  @override
  String get paymentProofRequired =>
      'Choose a receipt image and enter the transaction ID.';

  @override
  String get paymentNoMethods => 'No payment methods are currently available.';

  @override
  String get paymentUnavailable =>
      'A payment cannot be started for this job at its current stage.';

  @override
  String get paymentWaiting =>
      'Payment is processing. Refresh to check its status.';

  @override
  String get paymentSecured =>
      'Payment secured in escrow. The worker can now start the job.';

  @override
  String get paymentReleased => 'Payment has been released to the worker.';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String get paymentCashPending => 'Cash on completion selected';

  @override
  String get paymentCashCollected => 'Cash payment confirmed by both parties.';

  @override
  String get paymentInitiated => 'Payment started';

  @override
  String get paymentAwaitingVerification =>
      'Receipt received. Wait for verification before sending another payment.';

  @override
  String get paymentAwaitingApproval => 'Waiting for wallet payment approval.';

  @override
  String get paymentRefunded => 'Payment refunded.';

  @override
  String get paymentBankAccount => 'Transfer to this account';

  @override
  String get workerConfirmCashBtn => 'Confirm Cash Received';

  @override
  String get workerCashConfirmed => 'Cash receipt confirmed.';

  @override
  String get workerCashConfirmWaiting =>
      'Your confirmation was recorded. Waiting for the customer to confirm completion.';

  @override
  String get reviewTitle => 'Rate & Review';

  @override
  String get reviewRatingPrompt => 'How did the worker do?';

  @override
  String get reviewCommentLabel => 'Write a comment (optional)';

  @override
  String get reviewCommentHint =>
      'What stood out about the work, timing or communication?';

  @override
  String get reviewSubmitSuccess =>
      'Review posted. Thanks for helping others choose.';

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
  String get profileLogoutConfirm => 'Sign out of Kasib on this device?';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'We couldn’t reach Kasib. Check your connection and try again.';

  @override
  String get errorInsufficientCredits =>
      'Insufficient wallet credits. Please top up your wallet to bid on jobs.';

  @override
  String get emptyNoData => 'No items to show.';
}
