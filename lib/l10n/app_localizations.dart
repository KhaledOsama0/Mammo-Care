import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en')
  ];

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'Mammo Care'**
  String get appName;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'Your health, understood.'**
  String get brandTagline;

  /// No description provided for @brandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI-supported cancer screening and compassionate follow-up care, all in one secure place.'**
  String get brandSubtitle;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Early Detection Saves Lives'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Regular screening and early detection are your most powerful tools against breast cancer.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Guidance for Every Step'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Track your scans, understand your results, and stay close to your care team.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Safe & Secure'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Your health data is encrypted and only accessible to you and your trusted providers.'**
  String get onboardingBody3;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your care journey.'**
  String get signInSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @newToApp.
  ///
  /// In en, this message translates to:
  /// **'New to Mammo Care?'**
  String get newToApp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @firstNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter first name'**
  String get firstNameHint;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @lastNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter last name'**
  String get lastNameHint;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A secure space for your scans, reports, and care team.'**
  String get signUpSubtitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a secure verification code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get sendVerificationCode;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a reset link.'**
  String get resetPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get navDoctors;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get goodEvening;

  /// No description provided for @nextAppointment.
  ///
  /// In en, this message translates to:
  /// **'NEXT APPOINTMENT'**
  String get nextAppointment;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @newAiScan.
  ///
  /// In en, this message translates to:
  /// **'New AI scan'**
  String get newAiScan;

  /// No description provided for @uploadAnImage.
  ///
  /// In en, this message translates to:
  /// **'Upload an image'**
  String get uploadAnImage;

  /// No description provided for @viewReports.
  ///
  /// In en, this message translates to:
  /// **'View reports'**
  String get viewReports;

  /// No description provided for @recentResults.
  ///
  /// In en, this message translates to:
  /// **'{count} recent results'**
  String recentResults(int count);

  /// No description provided for @yourCarePlan.
  ///
  /// In en, this message translates to:
  /// **'Your care plan'**
  String get yourCarePlan;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @doingGreat.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great'**
  String get doingGreat;

  /// No description provided for @tasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks completed this week'**
  String tasksCompleted(int done, int total);

  /// No description provided for @dailyNote.
  ///
  /// In en, this message translates to:
  /// **'Daily note'**
  String get dailyNote;

  /// No description provided for @yourHealthHistory.
  ///
  /// In en, this message translates to:
  /// **'Your health history'**
  String get yourHealthHistory;

  /// No description provided for @securelyStored.
  ///
  /// In en, this message translates to:
  /// **'Securely stored, easy to understand.'**
  String get securelyStored;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterAiScans.
  ///
  /// In en, this message translates to:
  /// **'AI scans'**
  String get filterAiScans;

  /// No description provided for @filterClinical.
  ///
  /// In en, this message translates to:
  /// **'Clinical'**
  String get filterClinical;

  /// No description provided for @totalReports.
  ///
  /// In en, this message translates to:
  /// **'Total reports'**
  String get totalReports;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @needAction.
  ///
  /// In en, this message translates to:
  /// **'Need action'**
  String get needAction;

  /// No description provided for @addExternalReport.
  ///
  /// In en, this message translates to:
  /// **'Add an external report'**
  String get addExternalReport;

  /// No description provided for @statusLowConcern.
  ///
  /// In en, this message translates to:
  /// **'Low concern'**
  String get statusLowConcern;

  /// No description provided for @statusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get statusReviewed;

  /// No description provided for @statusNormalRange.
  ///
  /// In en, this message translates to:
  /// **'Normal range'**
  String get statusNormalRange;

  /// No description provided for @statusNeedAction.
  ///
  /// In en, this message translates to:
  /// **'Need action'**
  String get statusNeedAction;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @medicalOverview.
  ///
  /// In en, this message translates to:
  /// **'MEDICAL OVERVIEW'**
  String get medicalOverview;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @bloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood type'**
  String get bloodType;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @carePlan.
  ///
  /// In en, this message translates to:
  /// **'Care plan'**
  String get carePlan;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @careAndPreferences.
  ///
  /// In en, this message translates to:
  /// **'CARE & PREFERENCES'**
  String get careAndPreferences;

  /// No description provided for @healthInformation.
  ///
  /// In en, this message translates to:
  /// **'Health information'**
  String get healthInformation;

  /// No description provided for @conditionsAllergiesMeds.
  ///
  /// In en, this message translates to:
  /// **'Conditions, allergies, medications'**
  String get conditionsAllergiesMeds;

  /// No description provided for @privacyConsent.
  ///
  /// In en, this message translates to:
  /// **'Privacy & consent'**
  String get privacyConsent;

  /// No description provided for @controlDataUsage.
  ///
  /// In en, this message translates to:
  /// **'Control how your data is used'**
  String get controlDataUsage;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get notificationsTitle;

  /// No description provided for @appointmentReminders.
  ///
  /// In en, this message translates to:
  /// **'Appointment reminders'**
  String get appointmentReminders;

  /// No description provided for @reportUpdates.
  ///
  /// In en, this message translates to:
  /// **'Report updates'**
  String get reportUpdates;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Mammo Care · Version {version}'**
  String appVersion(String version);

  /// No description provided for @doctorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctorsTitle;

  /// No description provided for @searchDoctors.
  ///
  /// In en, this message translates to:
  /// **'Search doctors...'**
  String get searchDoctors;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get bookAppointment;

  /// No description provided for @aiScanTitle.
  ///
  /// In en, this message translates to:
  /// **'New AI Scan'**
  String get aiScanTitle;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocument;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @analyzeImage.
  ///
  /// In en, this message translates to:
  /// **'Analyze Image'**
  String get analyzeImage;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This AI scan is for informational purposes only and does not replace professional medical advice.'**
  String get disclaimer;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get errorInvalidEmail;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errorPasswordTooShort;

  /// No description provided for @errorPasswordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordsNotMatch;

  /// No description provided for @errorNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errorNetworkError;

  /// No description provided for @errorSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorSomethingWrong;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @patientId.
  ///
  /// In en, this message translates to:
  /// **'Patient ID'**
  String get patientId;

  /// No description provided for @uploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload both mammogram views (CC & MLO) for AI prediction, plus any extra medical reports.'**
  String get uploadSubtitle;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get chooseFile;

  /// No description provided for @chooseFileHint.
  ///
  /// In en, this message translates to:
  /// **'Any format (JPG, PNG, PDF, DICOM...) · up to 50 MB each'**
  String get chooseFileHint;

  /// No description provided for @ccViewTitle.
  ///
  /// In en, this message translates to:
  /// **'CC View (Cranio-Caudal)'**
  String get ccViewTitle;

  /// No description provided for @ccViewHint.
  ///
  /// In en, this message translates to:
  /// **'Required · Upload CC mammogram image'**
  String get ccViewHint;

  /// No description provided for @mloViewTitle.
  ///
  /// In en, this message translates to:
  /// **'MLO View (Medio-Lateral Oblique)'**
  String get mloViewTitle;

  /// No description provided for @mloViewHint.
  ///
  /// In en, this message translates to:
  /// **'Required · Upload MLO mammogram image'**
  String get mloViewHint;

  /// No description provided for @additionalFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Additional Medical Files (Optional)'**
  String get additionalFilesTitle;

  /// No description provided for @addExtraFiles.
  ///
  /// In en, this message translates to:
  /// **'Add extra files (PDF, reports...)'**
  String get addExtraFiles;

  /// No description provided for @bothViewsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload both CC and MLO views to start analysis.'**
  String get bothViewsRequired;

  /// No description provided for @liveAiBanner.
  ///
  /// In en, this message translates to:
  /// **'Live AI API Connected · POST /predict (CC + MLO)'**
  String get liveAiBanner;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Analyze & Save'**
  String get uploadFile;

  /// No description provided for @chooseDifferentFile.
  ///
  /// In en, this message translates to:
  /// **'Add more files'**
  String get chooseDifferentFile;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File exceeds the 50 MB limit.'**
  String get fileTooLarge;

  /// No description provided for @readyToUpload.
  ///
  /// In en, this message translates to:
  /// **'Ready to analyze'**
  String get readyToUpload;

  /// No description provided for @analyzingFiles.
  ///
  /// In en, this message translates to:
  /// **'Analyzing files with AI...'**
  String get analyzingFiles;

  /// No description provided for @uploadingFiles.
  ///
  /// In en, this message translates to:
  /// **'Uploading files securely...'**
  String get uploadingFiles;

  /// No description provided for @savingResult.
  ///
  /// In en, this message translates to:
  /// **'Saving report to your account...'**
  String get savingResult;

  /// No description provided for @mockModeBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo AI Mode · Results are simulated and saved to your Supabase backend'**
  String get mockModeBanner;

  /// No description provided for @analysisResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis Result'**
  String get analysisResultTitle;

  /// No description provided for @confidenceScore.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidenceScore;

  /// No description provided for @clinicalSummary.
  ///
  /// In en, this message translates to:
  /// **'Clinical Summary'**
  String get clinicalSummary;

  /// No description provided for @keyFindings.
  ///
  /// In en, this message translates to:
  /// **'Key Findings'**
  String get keyFindings;

  /// No description provided for @recommendedNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Recommended Next Steps'**
  String get recommendedNextSteps;

  /// No description provided for @attachedFiles.
  ///
  /// In en, this message translates to:
  /// **'Attached Files'**
  String get attachedFiles;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openFile;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} file(s)'**
  String filesCount(int count);

  /// No description provided for @noReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get noReportsYet;

  /// No description provided for @noReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your first scan or medical report to get an AI screening summary.'**
  String get noReportsSubtitle;

  /// No description provided for @startFirstScan.
  ///
  /// In en, this message translates to:
  /// **'Start New Scan'**
  String get startFirstScan;

  /// No description provided for @deleteReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete report?'**
  String get deleteReportTitle;

  /// No description provided for @deleteReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove this analysis and its attached files.'**
  String get deleteReportConfirm;

  /// No description provided for @reportDeleted.
  ///
  /// In en, this message translates to:
  /// **'Report deleted.'**
  String get reportDeleted;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @filterRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected / Failed'**
  String get filterRejected;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get phoneHint;

  /// No description provided for @selectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get selectDateOfBirth;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileSaved;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @signInRequiredAction.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to save and view your records.'**
  String get signInRequiredAction;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @demoAiBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo AI'**
  String get demoAiBadge;

  /// No description provided for @signOutConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirmPrompt;

  /// No description provided for @accountCreatedConfirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Account created! Please check your email to confirm your account.'**
  String get accountCreatedConfirmEmail;

  /// No description provided for @passwordResetSentPrompt.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to your email.'**
  String get passwordResetSentPrompt;

  /// No description provided for @passwordUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully. You can now sign in.'**
  String get passwordUpdatedSuccess;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
