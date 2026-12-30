import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur')
  ];

  /// App title
  ///
  /// In en, this message translates to:
  /// **'Kasib'**
  String get appName;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Skilled hands for every home.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Find help nearby or put your skills to work. Agree on a price before the job starts.'**
  String get welcomeMessage;

  /// No description provided for @jobFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell workers what you need'**
  String get jobFormTitle;

  /// No description provided for @jobFormHint.
  ///
  /// In en, this message translates to:
  /// **'Add the location, timing and a clear description so workers can quote a price.'**
  String get jobFormHint;

  /// No description provided for @jobProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 4 sections complete'**
  String jobProgress(int count);

  /// No description provided for @jobPreview.
  ///
  /// In en, this message translates to:
  /// **'Job preview'**
  String get jobPreview;

  /// No description provided for @jobPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a short job title'**
  String get jobPreviewTitle;

  /// No description provided for @jobPreviewLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose a city and area'**
  String get jobPreviewLocation;

  /// No description provided for @jobFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get jobFlexible;

  /// No description provided for @jobOpenBudget.
  ///
  /// In en, this message translates to:
  /// **'Open to offers'**
  String get jobOpenBudget;

  /// No description provided for @jobTimingBudget.
  ///
  /// In en, this message translates to:
  /// **'Timing and budget'**
  String get jobTimingBudget;

  /// No description provided for @jobAfterPost.
  ///
  /// In en, this message translates to:
  /// **'Once you post, verified workers in your area can send you offers.'**
  String get jobAfterPost;

  /// No description provided for @workerFeedHeading.
  ///
  /// In en, this message translates to:
  /// **'Jobs that match your skills'**
  String get workerFeedHeading;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Local help for your home'**
  String get tagline;

  /// No description provided for @authEmailSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Kasib'**
  String get authEmailSignInTitle;

  /// No description provided for @authLoginWithEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off with your jobs and offers.'**
  String get authLoginWithEmailSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authEmailInvalid;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required'**
  String get authEmailRequired;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authConfirmPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authConfirmPasswordMismatch;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpButton;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to Kasib? Create an account'**
  String get authNoAccountPrompt;

  /// No description provided for @authAlreadyAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authAlreadyAccountPrompt;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Kasib account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you’ll use Kasib, then enter your details.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get commonSelect;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @roleWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send you a 6-digit verification code'**
  String get authLoginSubtitle;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'03001234567'**
  String get authPhoneHint;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Pakistani mobile number (e.g. 03001234567)'**
  String get authPhoneInvalid;

  /// No description provided for @authSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get authSendOtp;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get authVerifyTitle;

  /// No description provided for @authVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code for {phone}.'**
  String authVerifySubtitle(String phone);

  /// No description provided for @authOtpHint.
  ///
  /// In en, this message translates to:
  /// **'123456'**
  String get authOtpHint;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get authVerify;

  /// No description provided for @authResendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get authResendOtp;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us your name and whether you want to hire or find work.'**
  String get authRegisterSubtitle;

  /// No description provided for @authNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authNameLabel;

  /// No description provided for @authNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ali Ahmed'**
  String get authNameHint;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get authNameRequired;

  /// No description provided for @authSelectRole.
  ///
  /// In en, this message translates to:
  /// **'I want to'**
  String get authSelectRole;

  /// No description provided for @authRoleCustomerDesc.
  ///
  /// In en, this message translates to:
  /// **'Post a job and compare offers from local workers.'**
  String get authRoleCustomerDesc;

  /// No description provided for @authRoleWorkerDesc.
  ///
  /// In en, this message translates to:
  /// **'Find nearby jobs and send customers your price.'**
  String get authRoleWorkerDesc;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMyJobs.
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get navMyJobs;

  /// No description provided for @navJobFeed.
  ///
  /// In en, this message translates to:
  /// **'Job Feed'**
  String get navJobFeed;

  /// No description provided for @navMyOffers.
  ///
  /// In en, this message translates to:
  /// **'My Offers'**
  String get navMyOffers;

  /// No description provided for @navWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get navWallet;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @statusPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get statusPosted;

  /// No description provided for @statusOffersReceived.
  ///
  /// In en, this message translates to:
  /// **'Offers Received'**
  String get statusOffersReceived;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get statusDisputed;

  /// No description provided for @homePostJobBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing at home?'**
  String get homePostJobBannerTitle;

  /// No description provided for @homePostJobBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Describe the job, compare local offers and choose who to hire.'**
  String get homePostJobBannerSubtitle;

  /// No description provided for @homePostJobBtn.
  ///
  /// In en, this message translates to:
  /// **'Post a job'**
  String get homePostJobBtn;

  /// No description provided for @homeCategories.
  ///
  /// In en, this message translates to:
  /// **'Choose a service'**
  String get homeCategories;

  /// No description provided for @homeRecentJobs.
  ///
  /// In en, this message translates to:
  /// **'Your recent jobs'**
  String get homeRecentJobs;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// No description provided for @jobCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Post a New Job'**
  String get jobCreateTitle;

  /// No description provided for @jobTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get jobTitleLabel;

  /// No description provided for @jobTitleHint.
  ///
  /// In en, this message translates to:
  /// **'For example, fix the leaking tap in my kitchen'**
  String get jobTitleHint;

  /// No description provided for @jobCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Category'**
  String get jobCategoryLabel;

  /// No description provided for @jobCategorySelect.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get jobCategorySelect;

  /// No description provided for @jobAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area / Sector'**
  String get jobAreaLabel;

  /// No description provided for @jobAreaSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Area'**
  String get jobAreaSelect;

  /// No description provided for @jobAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Detailed Address'**
  String get jobAddressLabel;

  /// No description provided for @jobAddressHint.
  ///
  /// In en, this message translates to:
  /// **'House number, street, sector/block'**
  String get jobAddressHint;

  /// No description provided for @jobPreferredTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'When do you need this done?'**
  String get jobPreferredTimeLabel;

  /// No description provided for @jobPreferredTimeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Today around 4:00 PM or Tomorrow morning'**
  String get jobPreferredTimeHint;

  /// No description provided for @jobBudgetMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Min Budget (PKR)'**
  String get jobBudgetMinLabel;

  /// No description provided for @jobBudgetMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Budget (PKR)'**
  String get jobBudgetMaxLabel;

  /// No description provided for @jobDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Problem Description'**
  String get jobDescriptionLabel;

  /// No description provided for @jobDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What’s wrong, where is it, and when did it start?'**
  String get jobDescriptionHint;

  /// No description provided for @jobPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos (Optional, up to 5)'**
  String get jobPhotosLabel;

  /// No description provided for @jobPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Show the problem up close and include a wider view of the area.'**
  String get jobPhotosHint;

  /// No description provided for @jobPostBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit Job Request'**
  String get jobPostBtn;

  /// No description provided for @jobPostingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Job posted. Check My Jobs for offers.'**
  String get jobPostingSuccess;

  /// No description provided for @jobDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Details'**
  String get jobDetailTitle;

  /// No description provided for @jobCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel Job'**
  String get jobCancelBtn;

  /// No description provided for @jobCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this job?'**
  String get jobCancelConfirmTitle;

  /// No description provided for @jobCancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this job? This cannot be undone.'**
  String get jobCancelConfirmMessage;

  /// No description provided for @jobStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start Job'**
  String get jobStartBtn;

  /// No description provided for @jobCompleteBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Job Completion'**
  String get jobCompleteBtn;

  /// No description provided for @jobCompleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the work finished?'**
  String get jobCompleteConfirmTitle;

  /// No description provided for @jobCompleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the work before confirming. This step can release payment to the worker.'**
  String get jobCompleteConfirmMessage;

  /// No description provided for @jobRateWorkerBtn.
  ///
  /// In en, this message translates to:
  /// **'Rate & Review Worker'**
  String get jobRateWorkerBtn;

  /// No description provided for @jobStartedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Work has started.'**
  String get jobStartedSuccess;

  /// No description provided for @jobCompletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Job complete. You can now rate the worker.'**
  String get jobCompletedSuccess;

  /// No description provided for @jobYourReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Review'**
  String get jobYourReviewLabel;

  /// No description provided for @jobContactWorker.
  ///
  /// In en, this message translates to:
  /// **'Contact Worker'**
  String get jobContactWorker;

  /// No description provided for @jobContactCustomer.
  ///
  /// In en, this message translates to:
  /// **'Contact Customer'**
  String get jobContactCustomer;

  /// No description provided for @jobOffersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Offers Received'**
  String jobOffersCount(int count);

  /// No description provided for @jobNoOffersYet.
  ///
  /// In en, this message translates to:
  /// **'No offers yet. You can compare prices here when workers respond.'**
  String get jobNoOffersYet;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @myJobsTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myJobsTabActive;

  /// No description provided for @myJobsTabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myJobsTabCompleted;

  /// No description provided for @myJobsTabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get myJobsTabCancelled;

  /// No description provided for @myJobsEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'No active jobs'**
  String get myJobsEmptyActive;

  /// No description provided for @myJobsEmptyCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs yet'**
  String get myJobsEmptyCompleted;

  /// No description provided for @myJobsEmptyCancelled.
  ///
  /// In en, this message translates to:
  /// **'No cancelled jobs'**
  String get myJobsEmptyCancelled;

  /// No description provided for @jobCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get jobCityLabel;

  /// No description provided for @jobCityAll.
  ///
  /// In en, this message translates to:
  /// **'All Cities'**
  String get jobCityAll;

  /// No description provided for @jobUploadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Uploading... {percent}%'**
  String jobUploadingProgress(int percent);

  /// No description provided for @jobCancelledSuccess.
  ///
  /// In en, this message translates to:
  /// **'Job cancelled successfully.'**
  String get jobCancelledSuccess;

  /// No description provided for @offerSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Price Offer'**
  String get offerSendTitle;

  /// No description provided for @offerPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Offer (PKR)'**
  String get offerPriceLabel;

  /// No description provided for @offerPriceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1500'**
  String get offerPriceHint;

  /// No description provided for @offerEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'When can you arrive?'**
  String get offerEtaLabel;

  /// No description provided for @offerEtaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 30 mins, 1 hour'**
  String get offerEtaHint;

  /// No description provided for @offerMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to Customer'**
  String get offerMessageLabel;

  /// No description provided for @offerMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Mention what your price includes and when you can start.'**
  String get offerMessageHint;

  /// No description provided for @offerBidFeeNotice.
  ///
  /// In en, this message translates to:
  /// **'Submitting this offer costs {fee} bid credits from your wallet.'**
  String offerBidFeeNotice(String fee);

  /// No description provided for @offerCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Wallet Balance: {balance} credits'**
  String offerCurrentBalance(String balance);

  /// No description provided for @offerSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit Offer'**
  String get offerSubmitBtn;

  /// No description provided for @offerAcceptBtn.
  ///
  /// In en, this message translates to:
  /// **'Accept Offer'**
  String get offerAcceptBtn;

  /// No description provided for @offerWithdrawBtn.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Offer'**
  String get offerWithdrawBtn;

  /// No description provided for @offerAcceptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept this Offer?'**
  String get offerAcceptConfirmTitle;

  /// No description provided for @offerAcceptConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You are accepting {workerName}\'s offer of {price}. Other offers will be declined and direct contact details will be shared.'**
  String offerAcceptConfirmMessage(String workerName, String price);

  /// No description provided for @offerStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get offerStatusPending;

  /// No description provided for @offerStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get offerStatusAccepted;

  /// No description provided for @offerStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get offerStatusRejected;

  /// No description provided for @offerStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get offerStatusWithdrawn;

  /// No description provided for @offerSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Offer sent. Track the response in My Offers.'**
  String get offerSubmittedSuccess;

  /// No description provided for @offerAcceptedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted! Choose a payment method before work starts.'**
  String get offerAcceptedSuccess;

  /// No description provided for @offerWithdrawnSuccess.
  ///
  /// In en, this message translates to:
  /// **'Offer withdrawn.'**
  String get offerWithdrawnSuccess;

  /// No description provided for @offerSortPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest Price'**
  String get offerSortPrice;

  /// No description provided for @offerSortRating.
  ///
  /// In en, this message translates to:
  /// **'Highest Rating'**
  String get offerSortRating;

  /// No description provided for @offerEmptyMine.
  ///
  /// In en, this message translates to:
  /// **'Send a price from the job feed to see your offers here.'**
  String get offerEmptyMine;

  /// No description provided for @offerDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer Details'**
  String get offerDetailTitle;

  /// No description provided for @offerProposedPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Offered Price'**
  String get offerProposedPriceLabel;

  /// No description provided for @offerEstimatedArrivalLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Arrival'**
  String get offerEstimatedArrivalLabel;

  /// No description provided for @offerSubmittedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get offerSubmittedAtLabel;

  /// No description provided for @offerMessageDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Worker Message'**
  String get offerMessageDetailsLabel;

  /// No description provided for @offerNoMessage.
  ///
  /// In en, this message translates to:
  /// **'No additional message provided.'**
  String get offerNoMessage;

  /// No description provided for @offerViewWorkerProfile.
  ///
  /// In en, this message translates to:
  /// **'View Worker Profile'**
  String get offerViewWorkerProfile;

  /// No description provided for @workerVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Worker verification'**
  String get workerVerificationTitle;

  /// No description provided for @workerVerificationInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get workerVerificationInProgressTitle;

  /// No description provided for @workerVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Your documents are under review. Once approved, you’ll see jobs in your service areas.'**
  String get workerVerificationPending;

  /// No description provided for @workerVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Verification was rejected: {reason}'**
  String workerVerificationRejected(String reason);

  /// No description provided for @workerVerificationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your 13-digit CNIC. Add clear photos of both sides and a photo of your business.'**
  String get workerVerificationPrompt;

  /// No description provided for @workerVerificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your profile and documents were submitted for verification.'**
  String get workerVerificationSubmitted;

  /// No description provided for @workerVerificationDocumentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Upload both CNIC sides and a business photo to submit verification.'**
  String get workerVerificationDocumentsRequired;

  /// No description provided for @workerCompleteProfileBtn.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get workerCompleteProfileBtn;

  /// No description provided for @workerViewVerificationStatus.
  ///
  /// In en, this message translates to:
  /// **'View verification status'**
  String get workerViewVerificationStatus;

  /// No description provided for @workerUpdateDocumentsBtn.
  ///
  /// In en, this message translates to:
  /// **'Update documents'**
  String get workerUpdateDocumentsBtn;

  /// No description provided for @workerCnicNumber.
  ///
  /// In en, this message translates to:
  /// **'CNIC Number (13 digits)'**
  String get workerCnicNumber;

  /// No description provided for @workerCnicFront.
  ///
  /// In en, this message translates to:
  /// **'CNIC Front Photo'**
  String get workerCnicFront;

  /// No description provided for @workerCnicBack.
  ///
  /// In en, this message translates to:
  /// **'CNIC Back Photo'**
  String get workerCnicBack;

  /// No description provided for @workerBio.
  ///
  /// In en, this message translates to:
  /// **'About you / Experience'**
  String get workerBio;

  /// No description provided for @workerYearsExp.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get workerYearsExp;

  /// No description provided for @workerBadgeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified Worker'**
  String get workerBadgeVerified;

  /// No description provided for @workerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Worker Profile & Verification'**
  String get workerProfileTitle;

  /// No description provided for @workerProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get workerProfilePhoto;

  /// No description provided for @workerBusinessPhoto.
  ///
  /// In en, this message translates to:
  /// **'Business photo (public)'**
  String get workerBusinessPhoto;

  /// No description provided for @workerCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Service Categories'**
  String get workerCategoriesLabel;

  /// No description provided for @workerAreasLabel.
  ///
  /// In en, this message translates to:
  /// **'Service Areas'**
  String get workerAreasLabel;

  /// No description provided for @workerAvailableToggle.
  ///
  /// In en, this message translates to:
  /// **'Available for new jobs'**
  String get workerAvailableToggle;

  /// No description provided for @workerProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Your profile is up to date.'**
  String get workerProfileSaved;

  /// No description provided for @workerFeedLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Get ready to send offers'**
  String get workerFeedLockedTitle;

  /// No description provided for @workerFeedLockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your CNIC and business photo for review. You can send offers after approval.'**
  String get workerFeedLockedSubtitle;

  /// No description provided for @workerFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching jobs right now. Try another service or area.'**
  String get workerFeedEmpty;

  /// No description provided for @workerFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get workerFilterAll;

  /// No description provided for @workerTierNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get workerTierNew;

  /// No description provided for @workerTierVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get workerTierVerified;

  /// No description provided for @workerTierTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get workerTierTopRated;

  /// No description provided for @workerTierPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get workerTierPro;

  /// No description provided for @workerJobsCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Jobs Completed'**
  String workerJobsCompletedLabel(int count);

  /// No description provided for @workerExperienceYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs experience'**
  String workerExperienceYearsLabel(int years);

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get walletTitle;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Credits'**
  String get walletBalance;

  /// No description provided for @walletTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get walletTransactions;

  /// No description provided for @walletNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'Top-ups and bid charges will appear here.'**
  String get walletNoTransactions;

  /// No description provided for @walletTopUpHint.
  ///
  /// In en, this message translates to:
  /// **'Use bank transfer or Raast to add bidding credits.'**
  String get walletTopUpHint;

  /// No description provided for @walletAddCredits.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get walletAddCredits;

  /// No description provided for @walletTopUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get walletTopUpTitle;

  /// No description provided for @walletTopUpInstructions.
  ///
  /// In en, this message translates to:
  /// **'Transfer the amount once. Upload the receipt and enter the transaction ID so we can verify it.'**
  String get walletTopUpInstructions;

  /// No description provided for @walletTopUpAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank or Raast account'**
  String get walletTopUpAccount;

  /// No description provided for @walletTopUpAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to this account'**
  String get walletTopUpAccountInfo;

  /// No description provided for @walletTopUpTxnIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer transaction ID'**
  String get walletTopUpTxnIdLabel;

  /// No description provided for @walletTopUpAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (PKR)'**
  String get walletTopUpAmount;

  /// No description provided for @walletTopUpAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get walletTopUpAmountInvalid;

  /// No description provided for @walletTopUpTxnRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the transfer transaction ID.'**
  String get walletTopUpTxnRequired;

  /// No description provided for @walletTopUpChooseProof.
  ///
  /// In en, this message translates to:
  /// **'Choose transfer receipt'**
  String get walletTopUpChooseProof;

  /// No description provided for @walletTopUpProofRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an image of your transfer receipt.'**
  String get walletTopUpProofRequired;

  /// No description provided for @walletTopUpSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit top-up request'**
  String get walletTopUpSubmit;

  /// No description provided for @walletTopUpSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Receipt submitted. Your balance will update after approval.'**
  String get walletTopUpSubmitted;

  /// No description provided for @walletTopUpNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank or Raast accounts are currently available. Please contact support.'**
  String get walletTopUpNoAccounts;

  /// No description provided for @walletTopUpHistory.
  ///
  /// In en, this message translates to:
  /// **'Top-up requests'**
  String get walletTopUpHistory;

  /// No description provided for @walletTopUpNoRequests.
  ///
  /// In en, this message translates to:
  /// **'You have not submitted any top-up requests.'**
  String get walletTopUpNoRequests;

  /// No description provided for @walletTopUpReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get walletTopUpReviewNote;

  /// No description provided for @walletTopUpPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get walletTopUpPending;

  /// No description provided for @walletTopUpApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get walletTopUpApproved;

  /// No description provided for @walletTopUpRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get walletTopUpRejected;

  /// No description provided for @walletCreditsUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} credits'**
  String walletCreditsUnit(String amount);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Job payment'**
  String get paymentTitle;

  /// No description provided for @paymentPayWorkerBtn.
  ///
  /// In en, this message translates to:
  /// **'Choose Payment Method'**
  String get paymentPayWorkerBtn;

  /// No description provided for @paymentStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatusTitle;

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Agreed amount'**
  String get paymentAmount;

  /// No description provided for @paymentWorkerPayoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Worker payout after fee'**
  String get paymentWorkerPayoutLabel;

  /// No description provided for @paymentChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'How would you like to pay?'**
  String get paymentChooseMethod;

  /// No description provided for @paymentSecureNote.
  ///
  /// In en, this message translates to:
  /// **'For digital payments, confirm completion only after you’ve checked the work. This releases the payment to the worker.'**
  String get paymentSecureNote;

  /// No description provided for @paymentMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet mobile number'**
  String get paymentMobileLabel;

  /// No description provided for @paymentMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the mobile number for this wallet payment.'**
  String get paymentMobileRequired;

  /// No description provided for @paymentInitiateBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue to Payment'**
  String get paymentInitiateBtn;

  /// No description provided for @paymentRefreshBtn.
  ///
  /// In en, this message translates to:
  /// **'Refresh Payment Status'**
  String get paymentRefreshBtn;

  /// No description provided for @paymentReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get paymentReferenceLabel;

  /// No description provided for @paymentCashInstructions.
  ///
  /// In en, this message translates to:
  /// **'Pay the worker directly in cash when the work is complete. The worker must also confirm receiving the cash.'**
  String get paymentCashInstructions;

  /// No description provided for @paymentCashCustomerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You confirmed cash payment.'**
  String get paymentCashCustomerConfirmed;

  /// No description provided for @paymentCashWorkerWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the worker to confirm cash receipt.'**
  String get paymentCashWorkerWaiting;

  /// No description provided for @paymentCashWorkerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The worker confirmed cash receipt.'**
  String get paymentCashWorkerConfirmed;

  /// No description provided for @paymentProofHeading.
  ///
  /// In en, this message translates to:
  /// **'Transfer proof'**
  String get paymentProofHeading;

  /// No description provided for @paymentTransferTxnIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank transaction ID'**
  String get paymentTransferTxnIdLabel;

  /// No description provided for @paymentChooseProofBtn.
  ///
  /// In en, this message translates to:
  /// **'Choose transfer receipt'**
  String get paymentChooseProofBtn;

  /// No description provided for @paymentSubmitProofBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit Transfer Proof'**
  String get paymentSubmitProofBtn;

  /// No description provided for @paymentProofRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a receipt image and enter the transaction ID.'**
  String get paymentProofRequired;

  /// No description provided for @paymentNoMethods.
  ///
  /// In en, this message translates to:
  /// **'No payment methods are currently available.'**
  String get paymentNoMethods;

  /// No description provided for @paymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A payment cannot be started for this job at its current stage.'**
  String get paymentUnavailable;

  /// No description provided for @paymentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Payment is processing. Refresh to check its status.'**
  String get paymentWaiting;

  /// No description provided for @paymentSecured.
  ///
  /// In en, this message translates to:
  /// **'Payment secured in escrow. The worker can now start the job.'**
  String get paymentSecured;

  /// No description provided for @paymentReleased.
  ///
  /// In en, this message translates to:
  /// **'Payment has been released to the worker.'**
  String get paymentReleased;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentFailed;

  /// No description provided for @paymentCashPending.
  ///
  /// In en, this message translates to:
  /// **'Cash on completion selected'**
  String get paymentCashPending;

  /// No description provided for @paymentCashCollected.
  ///
  /// In en, this message translates to:
  /// **'Cash payment confirmed by both parties.'**
  String get paymentCashCollected;

  /// No description provided for @paymentInitiated.
  ///
  /// In en, this message translates to:
  /// **'Payment started'**
  String get paymentInitiated;

  /// No description provided for @paymentAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Receipt received. Wait for verification before sending another payment.'**
  String get paymentAwaitingVerification;

  /// No description provided for @paymentAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for wallet payment approval.'**
  String get paymentAwaitingApproval;

  /// No description provided for @paymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'Payment refunded.'**
  String get paymentRefunded;

  /// No description provided for @paymentBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Transfer to this account'**
  String get paymentBankAccount;

  /// No description provided for @workerConfirmCashBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cash Received'**
  String get workerConfirmCashBtn;

  /// No description provided for @workerCashConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Cash receipt confirmed.'**
  String get workerCashConfirmed;

  /// No description provided for @workerCashConfirmWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your confirmation was recorded. Waiting for the customer to confirm completion.'**
  String get workerCashConfirmWaiting;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate & Review'**
  String get reviewTitle;

  /// No description provided for @reviewRatingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How did the worker do?'**
  String get reviewRatingPrompt;

  /// No description provided for @reviewCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Write a comment (optional)'**
  String get reviewCommentLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'What stood out about the work, timing or communication?'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Review posted. Thanks for helping others choose.'**
  String get reviewSubmitSuccess;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get profileThemeDark;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Kasib on this device?'**
  String get profileLogoutConfirm;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t reach Kasib. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorInsufficientCredits.
  ///
  /// In en, this message translates to:
  /// **'Insufficient wallet credits. Please top up your wallet to bid on jobs.'**
  String get errorInsufficientCredits;

  /// No description provided for @emptyNoData.
  ///
  /// In en, this message translates to:
  /// **'No items to show.'**
  String get emptyNoData;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
