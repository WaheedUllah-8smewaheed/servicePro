// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'کاسب';

  @override
  String get welcomeHeadline => 'ہر گھر کے لیے ہنرمند افراد';

  @override
  String get welcomeMessage =>
      'قریب ہی مدد تلاش کریں یا اپنے ہنر سے کمائیں۔ کام شروع ہونے سے پہلے قیمت طے کریں۔';

  @override
  String get jobFormTitle => 'کاریگر کو کام کی تفصیل بتائیں';

  @override
  String get jobFormHint =>
      'جگہ، وقت اور تفصیل شامل کریں تاکہ کاریگر قیمت بتا سکیں۔';

  @override
  String jobProgress(int count) {
    return '۴ میں سے $count حصے مکمل';
  }

  @override
  String get jobPreview => 'کام کا پیش منظر';

  @override
  String get jobPreviewTitle => 'کام کا مختصر عنوان لکھیں';

  @override
  String get jobPreviewLocation => 'شہر اور علاقہ منتخب کریں';

  @override
  String get jobFlexible => 'وقت طے نہیں';

  @override
  String get jobOpenBudget => 'پیشکشوں کا انتظار ہے';

  @override
  String get jobTimingBudget => 'وقت اور بجٹ';

  @override
  String get jobAfterPost =>
      'کام پوسٹ ہونے پر آپ کے علاقے کے تصدیق شدہ کاریگر پیشکش بھیج سکیں گے۔';

  @override
  String get workerFeedHeading => 'آپ کے ہنر کے مطابق کام';

  @override
  String get tagline => 'آپ کے گھر کے لیے مقامی خدمات';

  @override
  String get authEmailSignInTitle => 'کاسب میں سائن اِن کریں';

  @override
  String get authLoginWithEmailSubtitle =>
      'اپنے کام اور پیشکشیں دیکھنے کے لیے واپس آئیں۔';

  @override
  String get authEmailLabel => 'ای میل ایڈریس';

  @override
  String get authPasswordLabel => 'پاس ورڈ';

  @override
  String get authConfirmPasswordLabel => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get authEmailInvalid => 'درست ای میل ایڈریس درج کریں';

  @override
  String get authEmailRequired => 'ای میل ایڈریس درکار ہے';

  @override
  String get authPasswordRequired => 'پاس ورڈ درکار ہے';

  @override
  String get authPasswordTooShort => 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے';

  @override
  String get authConfirmPasswordMismatch => 'پاس ورڈ ایک جیسے نہیں ہیں';

  @override
  String get authSignInButton => 'سائن اِن';

  @override
  String get authSignUpButton => 'اکاؤنٹ بنائیں';

  @override
  String get authNoAccountPrompt => 'کاسب پر نئے ہیں؟ اکاؤنٹ بنائیں';

  @override
  String get authAlreadyAccountPrompt => 'پہلے سے اکاؤنٹ ہے؟ سائن اِن کریں';

  @override
  String get authCreateAccountTitle => 'اپنا کاسب اکاؤنٹ بنائیں';

  @override
  String get authCreateAccountSubtitle =>
      'اپنی تفصیلات درج کریں اور بتائیں کہ آپ کاسب کیسے استعمال کرنا چاہتے ہیں۔';

  @override
  String get commonContinue => 'آگے بڑھیں';

  @override
  String get commonCancel => 'منسوخ کریں';

  @override
  String get commonConfirm => 'تصدیق کریں';

  @override
  String get commonSubmit => 'جمع کرائیں';

  @override
  String get commonRetry => 'دوبارہ کوشش کریں';

  @override
  String get commonSave => 'محفوظ کریں';

  @override
  String get commonBack => 'پیچھے';

  @override
  String get commonDone => 'مکمل';

  @override
  String get commonClose => 'بند کریں';

  @override
  String get commonEdit => 'تبدیل کریں';

  @override
  String get commonDelete => 'حذف کریں';

  @override
  String get commonSearch => 'تلاش کریں';

  @override
  String get commonSelect => 'منتخب کریں';

  @override
  String get commonRequired => 'لازمی';

  @override
  String get commonOptional => 'اختیاری';

  @override
  String get roleCustomer => 'کسٹمر';

  @override
  String get roleWorker => 'ہنر مند کاریگر';

  @override
  String get authLoginTitle => 'اپنا موبائل نمبر درج کریں';

  @override
  String get authLoginSubtitle => 'ہم آپ کو 6 ہندسوں کا تصدیقی کوڈ بھیجیں گے';

  @override
  String get authPhoneLabel => 'موبائل نمبر';

  @override
  String get authPhoneHint => '03001234567';

  @override
  String get authPhoneInvalid =>
      'درست پاکستانی موبائل نمبر درج کریں (مثال: 03001234567)';

  @override
  String get authSendOtp => 'کوڈ حاصل کریں';

  @override
  String get authVerifyTitle => 'تصدیقی کوڈ';

  @override
  String authVerifySubtitle(String phone) {
    return '$phone کے لیے چھ ہندسوں کا کوڈ درج کریں۔';
  }

  @override
  String get authOtpHint => '123456';

  @override
  String get authVerify => 'تصدیق کریں اور آگے بڑھیں';

  @override
  String get authResendOtp => 'کوڈ دوبارہ بھیجیں';

  @override
  String get authRegisterTitle => 'اپنی پروفائل مکمل کریں';

  @override
  String get authRegisterSubtitle =>
      'اپنا نام لکھیں اور بتائیں کہ آپ کو کاریگر چاہیے یا کام۔';

  @override
  String get authNameLabel => 'پورا نام';

  @override
  String get authNameHint => 'مثال: علی احمد';

  @override
  String get authNameRequired => 'براہ کرم اپنا نام درج کریں';

  @override
  String get authSelectRole => 'میری حیثیت ہے';

  @override
  String get authRoleCustomerDesc =>
      'کام پوسٹ کریں اور مقامی کاریگروں کی پیشکشوں کا موازنہ کریں۔';

  @override
  String get authRoleWorkerDesc =>
      'قریبی کام تلاش کریں اور گاہکوں کو اپنی قیمت بتائیں۔';

  @override
  String get navHome => 'ہوم';

  @override
  String get navMyJobs => 'میرے کام';

  @override
  String get navJobFeed => 'کاموں کی فہرست';

  @override
  String get navMyOffers => 'میری پیشکشیں';

  @override
  String get navWallet => 'والیٹ';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get statusPosted => 'پوسٹ ہو گیا';

  @override
  String get statusOffersReceived => 'بولیاں موصول';

  @override
  String get statusAccepted => 'قبول شدہ';

  @override
  String get statusInProgress => 'جاری ہے';

  @override
  String get statusCompleted => 'مکمل شدہ';

  @override
  String get statusCancelled => 'منسوخ شدہ';

  @override
  String get statusDisputed => 'تنازعہ زیر غور';

  @override
  String get homePostJobBannerTitle => 'گھر میں کیا کام کروانا ہے؟';

  @override
  String get homePostJobBannerSubtitle =>
      'کام کی تفصیل بتائیں، مقامی پیشکشیں دیکھیں اور کاریگر منتخب کریں۔';

  @override
  String get homePostJobBtn => 'کام پوسٹ کریں';

  @override
  String get homeCategories => 'خدمت منتخب کریں';

  @override
  String get homeRecentJobs => 'آپ کے حالیہ کام';

  @override
  String get homeViewAll => 'سب دیکھیں';

  @override
  String get jobCreateTitle => 'نیا کام پوسٹ کریں';

  @override
  String get jobTitleLabel => 'آپ کو کس کام میں مدد درکار ہے؟';

  @override
  String get jobTitleHint => 'مثلاً باورچی خانے کا ٹپکتا نل ٹھیک کرنا ہے';

  @override
  String get jobCategoryLabel => 'سروس کی قسم';

  @override
  String get jobCategorySelect => 'قسم منتخب کریں';

  @override
  String get jobAreaLabel => 'علاقہ / سیکٹر';

  @override
  String get jobAreaSelect => 'علاقہ منتخب کریں';

  @override
  String get jobAddressLabel => 'مکمل پتہ';

  @override
  String get jobAddressHint => 'مکان نمبر، گلی نمبر، سیکٹر یا محلہ';

  @override
  String get jobPreferredTimeLabel => 'آپ کو یہ کام کب کروانا ہے؟';

  @override
  String get jobPreferredTimeHint => 'مثال: آج شام 4 بجے یا کل صبح';

  @override
  String get jobBudgetMinLabel => 'کم سے کم بجٹ (روپے)';

  @override
  String get jobBudgetMaxLabel => 'زیادہ سے زیادہ بجٹ (روپے)';

  @override
  String get jobDescriptionLabel => 'مسئلے کی تفصیل';

  @override
  String get jobDescriptionHint => 'مسئلہ کیا ہے، کہاں ہے اور کب سے ہے؟';

  @override
  String get jobPhotosLabel => 'تصاویر (اختیاری، زیادہ سے زیادہ 5)';

  @override
  String get jobPhotosHint =>
      'مسئلے کی قریب سے تصویر اور پوری جگہ کی ایک تصویر شامل کریں۔';

  @override
  String get jobPostBtn => 'کام کی درخواست جمع کریں';

  @override
  String get jobPostingSuccess =>
      'کام پوسٹ ہو گیا۔ پیشکشوں کے لیے میرے کام دیکھیں۔';

  @override
  String get jobDetailTitle => 'کام کی تفصیلات';

  @override
  String get jobCancelBtn => 'کام منسوخ کریں';

  @override
  String get jobCancelConfirmTitle => 'کیا آپ کام منسوخ کرنا چاہتے ہیں؟';

  @override
  String get jobCancelConfirmMessage =>
      'کیا آپ واقعی اس کام کو منسوخ کرنا چاہتے ہیں؟';

  @override
  String get jobStartBtn => 'کام شروع کریں';

  @override
  String get jobCompleteBtn => 'کام مکمل ہونے کی تصدیق کریں';

  @override
  String get jobCompleteConfirmTitle => 'کیا کام مکمل ہو گیا ہے؟';

  @override
  String get jobCompleteConfirmMessage =>
      'تصدیق سے پہلے کام دیکھ لیں۔ اس مرحلے پر کاریگر کو ادائیگی ہو سکتی ہے۔';

  @override
  String get jobRateWorkerBtn => 'کاریگر کو ریٹنگ دیں';

  @override
  String get jobStartedSuccess => 'کام شروع ہو گیا۔';

  @override
  String get jobCompletedSuccess =>
      'کام مکمل ہوا۔ اب آپ کاریگر کو ریٹنگ دے سکتے ہیں۔';

  @override
  String get jobYourReviewLabel => 'آپ کی رائے';

  @override
  String get jobContactWorker => 'کاریگر سے رابطہ کریں';

  @override
  String get jobContactCustomer => 'کسٹمر سے رابطہ کریں';

  @override
  String jobOffersCount(int count) {
    return '$count پیشکشیں موصول ہوئیں';
  }

  @override
  String get jobNoOffersYet =>
      'ابھی کوئی پیشکش نہیں۔ جواب آنے پر یہاں قیمتوں کا موازنہ کریں۔';

  @override
  String homeGreeting(String name) {
    return 'خوش آمدید، $name';
  }

  @override
  String get myJobsTabActive => 'جاری';

  @override
  String get myJobsTabCompleted => 'مکمل شدہ';

  @override
  String get myJobsTabCancelled => 'منسوخ شدہ';

  @override
  String get myJobsEmptyActive => 'کوئی جاری کام نہیں ہے';

  @override
  String get myJobsEmptyCompleted => 'ابھی تک کوئی مکمل کام نہیں';

  @override
  String get myJobsEmptyCancelled => 'کوئی منسوخ شدہ کام نہیں';

  @override
  String get jobCityLabel => 'شہر';

  @override
  String get jobCityAll => 'تمام شہر';

  @override
  String jobUploadingProgress(int percent) {
    return 'اپ لوڈ ہو رہا ہے... $percent%';
  }

  @override
  String get jobCancelledSuccess => 'کام کامیابی سے منسوخ کر دیا گیا۔';

  @override
  String get offerSendTitle => 'قیمت کی پیشکش بھیجیں';

  @override
  String get offerPriceLabel => 'آپ کی قیمت (روپے)';

  @override
  String get offerPriceHint => 'مثال: 1500';

  @override
  String get offerEtaLabel => 'آپ کتنی دیر میں پہنچ سکتے ہیں؟';

  @override
  String get offerEtaHint => 'مثال: 30 منٹ، 1 گھنٹہ';

  @override
  String get offerMessageLabel => 'کسٹمر کے لیے پیغام';

  @override
  String get offerMessageHint =>
      'بتائیں کہ قیمت میں کیا شامل ہے اور کام کب شروع کر سکتے ہیں۔';

  @override
  String offerBidFeeNotice(String fee) {
    return 'اس کام پر بولی لگانے کی فیس $fee کریڈٹ ہے جو آپ کے والیٹ سے کٹ جائے گی۔';
  }

  @override
  String offerCurrentBalance(String balance) {
    return 'موجودہ والیٹ بیلنس: $balance کریڈٹ';
  }

  @override
  String get offerSubmitBtn => 'پیشکش بھیجیں';

  @override
  String get offerAcceptBtn => 'پیشکش قبول کریں';

  @override
  String get offerWithdrawBtn => 'پیشکش واپس لیں';

  @override
  String get offerAcceptConfirmTitle => 'کیا یہ پیشکش قبول کرنی ہے؟';

  @override
  String offerAcceptConfirmMessage(String workerName, String price) {
    return 'آپ $workerName کی $price کی پیشکش قبول کر رہے ہیں۔ باقی پیشکشیں مسترد کر دی جائیں گی۔';
  }

  @override
  String get offerStatusPending => 'زیر التواء';

  @override
  String get offerStatusAccepted => 'قبول شدہ';

  @override
  String get offerStatusRejected => 'مسترد شدہ';

  @override
  String get offerStatusWithdrawn => 'واپس لی گئی';

  @override
  String get offerSubmittedSuccess =>
      'پیشکش بھیج دی گئی۔ جواب میری پیشکشیں میں دیکھیں۔';

  @override
  String get offerAcceptedSuccess =>
      'پیشکش قبول ہوگئی! کام شروع ہونے سے پہلے ادائیگی کا طریقہ منتخب کریں۔';

  @override
  String get offerWithdrawnSuccess => 'پیشکش واپس لے لی گئی۔';

  @override
  String get offerSortPrice => 'کم قیمت';

  @override
  String get offerSortRating => 'بہترین ریٹنگ';

  @override
  String get offerEmptyMine =>
      'کام کی فہرست سے قیمت بھیجیں۔ آپ کی پیشکش یہاں نظر آئے گی۔';

  @override
  String get offerDetailTitle => 'پیشکش کی تفصیلات';

  @override
  String get offerProposedPriceLabel => 'پیشکش کی قیمت';

  @override
  String get offerEstimatedArrivalLabel => 'پہنچنے کا اندازاً وقت';

  @override
  String get offerSubmittedAtLabel => 'پیشکش کا وقت';

  @override
  String get offerMessageDetailsLabel => 'کاریگر کا پیغام';

  @override
  String get offerNoMessage => 'کوئی اضافی پیغام درج نہیں کیا گیا۔';

  @override
  String get offerViewWorkerProfile => 'کاریگر کی پروفائل دیکھیں';

  @override
  String get workerVerificationTitle => 'کاریگر کی تصدیق';

  @override
  String get workerVerificationInProgressTitle => 'تصدیق جاری ہے';

  @override
  String get workerVerificationPending =>
      'آپ کے کاغذات زیرِ جائزہ ہیں۔ منظوری کے بعد آپ کے منتخب علاقوں کے کام دکھائی دیں گے۔';

  @override
  String workerVerificationRejected(String reason) {
    return 'تصدیق مسترد کر دی گئی: $reason';
  }

  @override
  String get workerVerificationPrompt =>
      'شناختی کارڈ کے ۱۳ ہندسے لکھیں۔ دونوں طرف کی واضح تصاویر اور کاروبار کی تصویر شامل کریں۔';

  @override
  String get workerVerificationSubmitted =>
      'آپ کی پروفائل اور دستاویزات تصدیق کے لیے جمع ہوگئی ہیں۔';

  @override
  String get workerVerificationDocumentsRequired =>
      'تصدیق کے لیے شناختی کارڈ کے دونوں رخ اور کاروبار کی تصویر اپ لوڈ کریں۔';

  @override
  String get workerCompleteProfileBtn => 'پروفائل مکمل کریں';

  @override
  String get workerViewVerificationStatus => 'تصدیق کی حالت دیکھیں';

  @override
  String get workerUpdateDocumentsBtn => 'دستاویزات اپ ڈیٹ کریں';

  @override
  String get workerCnicNumber => 'شناختی کارڈ نمبر (13 ہندسے)';

  @override
  String get workerCnicFront => 'شناختی کارڈ کا سامنے کا رخ';

  @override
  String get workerCnicBack => 'شناختی کارڈ کا پچھلا رخ';

  @override
  String get workerBio => 'اپنے بارے میں / کام کا تجربہ';

  @override
  String get workerYearsExp => 'تجربہ (سال)';

  @override
  String get workerBadgeVerified => 'تصدیق شدہ کاریگر';

  @override
  String get workerProfileTitle => 'کاریگر کی پروفائل اور تصدیق';

  @override
  String get workerProfilePhoto => 'پروفائل تصویر';

  @override
  String get workerBusinessPhoto => 'کاروبار کی تصویر (سب کو نظر آئے گی)';

  @override
  String get workerCategoriesLabel => 'آپ کی خدمات کی اقسام';

  @override
  String get workerAreasLabel => 'خدمت کے علاقے';

  @override
  String get workerAvailableToggle => 'نئے کاموں کے لیے دستیاب';

  @override
  String get workerProfileSaved => 'پروفائل اپ ڈیٹ ہو گیا۔';

  @override
  String get workerFeedLockedTitle => 'پیشکش بھیجنے کی تیاری کریں';

  @override
  String get workerFeedLockedSubtitle =>
      'شناختی کارڈ اور کاروبار کی تصویر جمع کرائیں۔ منظوری کے بعد پیشکش بھیج سکیں گے۔';

  @override
  String get workerFeedEmpty =>
      'فی الحال کوئی کام نہیں ملا۔ دوسری خدمت یا علاقہ منتخب کریں۔';

  @override
  String get workerFilterAll => 'سب';

  @override
  String get workerTierNew => 'نیا';

  @override
  String get workerTierVerified => 'تصدیق شدہ';

  @override
  String get workerTierTopRated => 'اعلیٰ ریٹنگ';

  @override
  String get workerTierPro => 'ماہر';

  @override
  String workerJobsCompletedLabel(int count) {
    return '$count کام مکمل';
  }

  @override
  String workerExperienceYearsLabel(int years) {
    return '$years سال کا تجربہ';
  }

  @override
  String get walletTitle => 'میرا والیٹ';

  @override
  String get walletBalance => 'دستیاب کریڈٹ';

  @override
  String get walletTransactions => 'لین دین کی تاریخ';

  @override
  String get walletNoTransactions => 'یہاں ٹاپ اپ اور پیشکش کی فیس نظر آئے گی۔';

  @override
  String get walletTopUpHint =>
      'پیشکش کے لیے بینک ٹرانسفر یا راست سے کریڈٹ شامل کریں۔';

  @override
  String get walletAddCredits => 'والیٹ میں رقم شامل کریں';

  @override
  String get walletTopUpTitle => 'والیٹ میں رقم شامل کریں';

  @override
  String get walletTopUpInstructions =>
      'رقم ایک بار بھیجیں۔ تصدیق کے لیے رسید اپ لوڈ کریں اور ٹرانزیکشن آئی ڈی درج کریں۔';

  @override
  String get walletTopUpAccount => 'بینک یا راست اکاؤنٹ';

  @override
  String get walletTopUpAccountInfo => 'اس اکاؤنٹ میں رقم منتقل کریں';

  @override
  String get walletTopUpTxnIdLabel => 'منتقلی کی ٹرانزیکشن آئی ڈی';

  @override
  String get walletTopUpAmount => 'رقم (روپے)';

  @override
  String get walletTopUpAmountInvalid => 'صفر سے زیادہ رقم درج کریں۔';

  @override
  String get walletTopUpTxnRequired => 'منتقلی کی ٹرانزیکشن آئی ڈی درج کریں۔';

  @override
  String get walletTopUpChooseProof => 'منتقلی کی رسید منتخب کریں';

  @override
  String get walletTopUpProofRequired => 'منتقلی کی رسید کی تصویر منتخب کریں۔';

  @override
  String get walletTopUpSubmit => 'والیٹ درخواست جمع کریں';

  @override
  String get walletTopUpSubmitted =>
      'رسید جمع ہو گئی۔ منظوری کے بعد بیلنس اپ ڈیٹ ہو گا۔';

  @override
  String get walletTopUpNoAccounts =>
      'فی الحال کوئی بینک یا راست اکاؤنٹ دستیاب نہیں۔ سپورٹ سے رابطہ کریں۔';

  @override
  String get walletTopUpHistory => 'والیٹ میں رقم شامل کرنے کی درخواستیں';

  @override
  String get walletTopUpNoRequests =>
      'آپ نے ابھی تک والیٹ میں رقم شامل کرنے کی درخواست نہیں دی۔';

  @override
  String get walletTopUpReviewNote => 'جانچ کا نوٹ';

  @override
  String get walletTopUpPending => 'جانچ کے انتظار میں';

  @override
  String get walletTopUpApproved => 'منظور شدہ';

  @override
  String get walletTopUpRejected => 'مسترد شدہ';

  @override
  String walletCreditsUnit(String amount) {
    return '$amount کریڈٹ';
  }

  @override
  String get paymentTitle => 'کام کی ادائیگی';

  @override
  String get paymentPayWorkerBtn => 'ادائیگی کا طریقہ منتخب کریں';

  @override
  String get paymentStatusTitle => 'ادائیگی کی حالت';

  @override
  String get paymentAmount => 'طے شدہ رقم';

  @override
  String get paymentWorkerPayoutLabel => 'فیس کے بعد کاریگر کو ادائیگی';

  @override
  String get paymentChooseMethod => 'آپ ادائیگی کیسے کرنا چاہتے ہیں؟';

  @override
  String get paymentSecureNote =>
      'ڈیجیٹل ادائیگی میں کام دیکھنے کے بعد ہی تکمیل کی تصدیق کریں۔ اس سے رقم کاریگر کو مل جائے گی۔';

  @override
  String get paymentMobileLabel => 'والٹ موبائل نمبر';

  @override
  String get paymentMobileRequired =>
      'اس والٹ ادائیگی کے لیے موبائل نمبر درج کریں۔';

  @override
  String get paymentInitiateBtn => 'ادائیگی جاری رکھیں';

  @override
  String get paymentRefreshBtn => 'ادائیگی کی حالت تازہ کریں';

  @override
  String get paymentReferenceLabel => 'ادائیگی کا حوالہ';

  @override
  String get paymentCashInstructions =>
      'کام مکمل ہونے پر کاریگر کو نقد رقم دیں۔ کاریگر کو بھی رقم وصول ہونے کی تصدیق کرنا ہوگی۔';

  @override
  String get paymentCashCustomerConfirmed =>
      'آپ نے نقد ادائیگی کی تصدیق کر دی ہے۔';

  @override
  String get paymentCashWorkerWaiting =>
      'کاریگر کی نقد رقم وصول ہونے کی تصدیق کا انتظار ہے۔';

  @override
  String get paymentCashWorkerConfirmed =>
      'کاریگر نے نقد رقم وصول ہونے کی تصدیق کر دی ہے۔';

  @override
  String get paymentProofHeading => 'منتقلی کا ثبوت';

  @override
  String get paymentTransferTxnIdLabel => 'بینک ٹرانزیکشن آئی ڈی';

  @override
  String get paymentChooseProofBtn => 'منتقلی کی رسید منتخب کریں';

  @override
  String get paymentSubmitProofBtn => 'منتقلی کا ثبوت جمع کریں';

  @override
  String get paymentProofRequired =>
      'رسید کی تصویر منتخب کریں اور ٹرانزیکشن آئی ڈی درج کریں۔';

  @override
  String get paymentNoMethods => 'فی الحال ادائیگی کا کوئی طریقہ دستیاب نہیں۔';

  @override
  String get paymentUnavailable =>
      'کام کی موجودہ حالت میں ادائیگی شروع نہیں کی جا سکتی۔';

  @override
  String get paymentWaiting =>
      'ادائیگی پر کارروائی ہو رہی ہے۔ صورتحال دیکھنے کے لیے ریفریش کریں۔';

  @override
  String get paymentSecured =>
      'ادائیگی محفوظ ہے۔ کاریگر اب کام شروع کر سکتا ہے۔';

  @override
  String get paymentReleased => 'ادائیگی کاریگر کو جاری کر دی گئی ہے۔';

  @override
  String get paymentFailed => 'ادائیگی ناکام ہوگئی';

  @override
  String get paymentCashPending => 'کام مکمل ہونے پر نقد ادائیگی منتخب ہے';

  @override
  String get paymentCashCollected =>
      'دونوں فریقوں نے نقد ادائیگی کی تصدیق کر دی ہے۔';

  @override
  String get paymentInitiated => 'ادائیگی شروع ہوگئی';

  @override
  String get paymentAwaitingVerification =>
      'رسید مل گئی۔ دوبارہ ادائیگی سے پہلے تصدیق کا انتظار کریں۔';

  @override
  String get paymentAwaitingApproval => 'والٹ ادائیگی کی منظوری کا انتظار ہے۔';

  @override
  String get paymentRefunded => 'ادائیگی واپس کر دی گئی۔';

  @override
  String get paymentBankAccount => 'اس اکاؤنٹ میں رقم منتقل کریں';

  @override
  String get workerConfirmCashBtn => 'نقد رقم وصول ہونے کی تصدیق کریں';

  @override
  String get workerCashConfirmed => 'نقد رقم وصول ہونے کی تصدیق ہوگئی۔';

  @override
  String get workerCashConfirmWaiting =>
      'آپ کی تصدیق درج ہوگئی۔ کسٹمر کی تکمیل کی تصدیق کا انتظار ہے۔';

  @override
  String get reviewTitle => 'ریٹنگ اور رائے';

  @override
  String get reviewRatingPrompt => 'کاریگر کا کام کیسا رہا؟';

  @override
  String get reviewCommentLabel => 'تبصرہ لکھیں (اختیاری)';

  @override
  String get reviewCommentHint =>
      'کام، وقت یا بات چیت کے بارے میں اپنا تجربہ بتائیں۔';

  @override
  String get reviewSubmitSuccess =>
      'رائے شائع ہو گئی۔ دوسروں کی رہنمائی کا شکریہ۔';

  @override
  String get profileLanguage => 'زبان (Language)';

  @override
  String get profileTheme => 'تھیم';

  @override
  String get profileThemeSystem => 'سسٹم کے مطابق';

  @override
  String get profileThemeLight => 'لائٹ موڈ';

  @override
  String get profileThemeDark => 'ڈارک موڈ';

  @override
  String get profileLogout => 'لاگ آؤٹ';

  @override
  String get profileLogoutConfirm => 'اس ڈیوائس پر کاسب سے سائن آؤٹ کریں؟';

  @override
  String get errorGeneric => 'کوئی مسئلہ پیش آ گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get errorNetwork =>
      'کاسب سے رابطہ نہیں ہو سکا۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get errorInsufficientCredits =>
      'والیٹ میں کریڈٹ ناکافی ہے۔ بولی لگانے کے لیے اپنے والیٹ میں کریڈٹ شامل کریں۔';

  @override
  String get emptyNoData => 'کوئی ڈیٹا موجود نہیں ہے۔';
}
