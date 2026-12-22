// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'مامو كير';

  @override
  String get brandTagline => 'صحتك في أيدٍ أمينة.';

  @override
  String get brandSubtitle =>
      'فحص السرطان بدعم الذكاء الاصطناعي ومتابعة شاملة بعناية، في مكان واحد آمن.';

  @override
  String get onboardingTitle1 => 'الاكتشاف المبكر ينقذ الأرواح';

  @override
  String get onboardingBody1 =>
      'الفحص المنتظم والاكتشاف المبكر هما أقوى أسلحتك في مواجهة سرطان الثدي.';

  @override
  String get onboardingTitle2 => 'إرشادك في كل خطوة';

  @override
  String get onboardingBody2 =>
      'تابع فحوصاتك، افهم نتائجك، وابق على تواصل مع فريق رعايتك.';

  @override
  String get onboardingTitle3 => 'آمن وموثوق';

  @override
  String get onboardingBody3 =>
      'بياناتك الصحية مشفرة ولا يمكن الوصول إليها إلا لك ولمقدمي الرعاية الموثوقين.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get skipForNow => 'تخطي الآن';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get signInSubtitle => 'سجل دخولك لمتابعة رحلتك الصحية.';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get newToApp => 'جديد على مامو كير؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get fullNameHint => 'أدخل اسمك الكامل';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get firstNameHint => 'أدخل الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get lastNameHint => 'أدخل اسم العائلة';

  @override
  String get signUpSubtitle =>
      'مساحة آمنة لفحوصاتك وتقاريرك وفريق رعايتك الصحية.';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رمز تحقق آمن.';

  @override
  String get sendVerificationCode => 'إرسال رمز التحقق';

  @override
  String get invalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get passwordTooShort => 'يجب ألا تقل كلمة المرور عن 6 خانات';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get confirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordSubtitle =>
      'أدخل بريدك الإلكتروني لاستلام رابط إعادة التعيين.';

  @override
  String get sendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navReports => 'التقارير';

  @override
  String get navDoctors => 'الأطباء';

  @override
  String get navProfile => 'حسابي';

  @override
  String get goodMorning => 'صباح الخير،';

  @override
  String get goodAfternoon => 'مساء الخير،';

  @override
  String get goodEvening => 'مساء النور،';

  @override
  String get nextAppointment => 'الموعد القادم';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get newAiScan => 'فحص ذكاء اصطناعي';

  @override
  String get uploadAnImage => 'رفع صورة';

  @override
  String get viewReports => 'عرض التقارير';

  @override
  String recentResults(int count) {
    return '$count نتيجة حديثة';
  }

  @override
  String get yourCarePlan => 'خطة رعايتك';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get doingGreat => 'أداؤك رائع';

  @override
  String tasksCompleted(int done, int total) {
    return '$done من $total مهام مكتملة هذا الأسبوع';
  }

  @override
  String get dailyNote => 'ملاحظة يومية';

  @override
  String get yourHealthHistory => 'سجلك الصحي';

  @override
  String get securelyStored => 'محفوظ بأمان، سهل الفهم.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterAiScans => 'فحوص الذكاء الاصطناعي';

  @override
  String get filterClinical => 'السريري';

  @override
  String get totalReports => 'إجمالي التقارير';

  @override
  String get thisYear => 'هذا العام';

  @override
  String get needAction => 'يحتاج إجراء';

  @override
  String get addExternalReport => 'إضافة تقرير خارجي';

  @override
  String get statusLowConcern => 'مخاوف منخفضة';

  @override
  String get statusReviewed => 'تمت المراجعة';

  @override
  String get statusNormalRange => 'ضمن النطاق الطبيعي';

  @override
  String get statusNeedAction => 'يحتاج إجراء';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get editProfile => 'تعديل الملف';

  @override
  String get medicalOverview => 'النظرة الطبية العامة';

  @override
  String get verified => 'موثق';

  @override
  String get bloodType => 'فصيلة الدم';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get carePlan => 'خطة الرعاية';

  @override
  String get active => 'نشطة';

  @override
  String get careAndPreferences => 'الرعاية والتفضيلات';

  @override
  String get healthInformation => 'المعلومات الصحية';

  @override
  String get conditionsAllergiesMeds => 'الحالات، الحساسية، الأدوية';

  @override
  String get privacyConsent => 'الخصوصية والموافقة';

  @override
  String get controlDataUsage => 'تحكم في كيفية استخدام بياناتك';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get appointmentReminders => 'تذكيرات المواعيد';

  @override
  String get reportUpdates => 'تحديثات التقارير';

  @override
  String appVersion(String version) {
    return 'مامو كير · الإصدار $version';
  }

  @override
  String get doctorsTitle => 'الأطباء';

  @override
  String get searchDoctors => 'البحث عن طبيب...';

  @override
  String get bookAppointment => 'حجز موعد';

  @override
  String get aiScanTitle => 'فحص ذكاء اصطناعي جديد';

  @override
  String get uploadDocument => 'رفع مستند';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get analyzeImage => 'تحليل الصورة';

  @override
  String get disclaimer =>
      'هذا الفحص بالذكاء الاصطناعي للأغراض الإعلامية فقط ولا يُغني عن الاستشارة الطبية المتخصصة.';

  @override
  String get errorRequired => 'هذا الحقل مطلوب';

  @override
  String get errorInvalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get errorPasswordTooShort =>
      'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get errorPasswordsNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorNetworkError => 'خطأ في الشبكة. يرجى التحقق من اتصالك.';

  @override
  String get errorSomethingWrong => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get themeTitle => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'إعداد النظام';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get back => 'رجوع';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get noData => 'لا توجد بيانات متاحة';

  @override
  String get patientId => 'رقم المريض';

  @override
  String get uploadSubtitle =>
      'ارفع صورتي الماموجرام (CC و MLO) لتحليل الذكاء الاصطناعي، ويمكنك إرفاق أي ملفات أو تقارير إضافية.';

  @override
  String get chooseFile => 'اختر ملفات';

  @override
  String get chooseFileHint =>
      'أي صيغة (JPG, PNG, PDF, DICOM...) · حتى 50 ميجابايت للملف';

  @override
  String get ccViewTitle => 'صورة CC (زاوية رأسية)';

  @override
  String get ccViewHint => 'مطلوبة · اختر صورة الأشعة بزاوية CC';

  @override
  String get mloViewTitle => 'صورة MLO (زاوية مائلة)';

  @override
  String get mloViewHint => 'مطلوبة · اختر صورة الأشعة بزاوية MLO';

  @override
  String get additionalFilesTitle => 'ملفات طبية إضافية (اختياري)';

  @override
  String get addExtraFiles => 'إضافة ملفات أخرى (PDF، تقارير...)';

  @override
  String get bothViewsRequired => 'يرجى رفع صورتي CC و MLO معاً لبدء التحليل.';

  @override
  String get liveAiBanner =>
      'متصل بـ API الذكاء الاصطناعي · POST /predict (CC + MLO)';

  @override
  String get uploadFile => 'تحليل وحفظ';

  @override
  String get chooseDifferentFile => 'إضافة ملفات أخرى';

  @override
  String get fileTooLarge => 'حجم الملف أكبر من الحد الأقصى 50 ميجابايت.';

  @override
  String get readyToUpload => 'جاهز للتحليل';

  @override
  String get analyzingFiles => 'جاري فحص الملفات بالذكاء الاصطناعي...';

  @override
  String get uploadingFiles => 'جاري رفع الملفات بأمان...';

  @override
  String get savingResult => 'جاري حفظ التقرير في حسابك...';

  @override
  String get mockModeBanner =>
      'وضع التجربة (Mock AI) · النتائج تجريبية وتُحفظ فعلياً في Supabase';

  @override
  String get analysisResultTitle => 'نتيجة التحليل';

  @override
  String get confidenceScore => 'نسبة الثقة';

  @override
  String get clinicalSummary => 'الملخص الطبي';

  @override
  String get keyFindings => 'أبرز الملاحظات';

  @override
  String get recommendedNextSteps => 'الخطوات المقترحة';

  @override
  String get attachedFiles => 'الملفات المرفقة';

  @override
  String get openFile => 'فتح';

  @override
  String filesCount(int count) {
    return '$count ملف';
  }

  @override
  String get noReportsYet => 'لا توجد تقارير بعد';

  @override
  String get noReportsSubtitle =>
      'ارفع أول أشعة أو ملف طبي للحصول على ملخص فحص بالذكاء الاصطناعي.';

  @override
  String get startFirstScan => 'ابدأ فحصاً جديداً';

  @override
  String get deleteReportTitle => 'حذف التقرير؟';

  @override
  String get deleteReportConfirm =>
      'سيتم حذف هذا التحليل وجميع الملفات المرفقة به نهائياً.';

  @override
  String get reportDeleted => 'تم حذف التقرير.';

  @override
  String get filterCompleted => 'مكتمل';

  @override
  String get filterRejected => 'مرفوض / فشل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get phoneHint => 'أدخل رقم هاتفك';

  @override
  String get selectDateOfBirth => 'اختر تاريخ الميلاد';

  @override
  String get profileSaved => 'تم تحديث الملف الشخصي بنجاح.';

  @override
  String get personalDetails => 'البيانات الشخصية';

  @override
  String get signInRequiredAction => 'يرجى تسجيل الدخول لحفظ وعرض سجلاتك.';

  @override
  String get navScan => 'فحص';

  @override
  String get demoAiBadge => 'ذكاء اصطناعي تجريبي';

  @override
  String get signOutConfirmPrompt => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get accountCreatedConfirmEmail =>
      'تم إنشاء الحساب بنجاح! يرجى مراجعة بريدك الإلكتروني لتأكيد حسابك.';

  @override
  String get passwordResetSentPrompt =>
      'تم إرسال رابط استعادة كلمة المرور إلى بريدك الإلكتروني.';

  @override
  String get passwordUpdatedSuccess =>
      'تم تغيير كلمة المرور بنجاح. يمكنك تسجيل الدخول الآن.';
}
