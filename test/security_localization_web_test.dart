import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mammo_care/core/config/supabase_config.dart';
import 'package:mammo_care/core/constants/app_constants.dart';
import 'package:mammo_care/core/localization/locale_cubit.dart';
import 'package:mammo_care/core/router/app_router.dart';
import 'package:mammo_care/core/router/app_routes.dart';
import 'package:mammo_care/core/theme/app_text_styles.dart';
import 'package:mammo_care/core/theme/app_theme.dart';
import 'package:mammo_care/core/theme/theme_cubit.dart';
import 'package:mammo_care/core/utils/app_error_formatter.dart';
import 'package:mammo_care/features/analyses/model/analysis_file_model.dart';
import 'package:mammo_care/features/analyses/model/analysis_model.dart';
import 'package:mammo_care/features/analyses/model/analysis_result_details.dart';
import 'package:mammo_care/features/analyses/model/analysis_status.dart';
import 'package:mammo_care/features/analyses/model/picked_upload_file.dart';
import 'package:mammo_care/features/analyses/presentation/screens/analysis_result_screen.dart';
import 'package:mammo_care/features/analyses/presentation/screens/reports_screen.dart';
import 'package:mammo_care/features/analyses/repository/analysis_repository.dart';
import 'package:mammo_care/features/analyses/service/dio_ai_analysis_service.dart';
import 'package:mammo_care/features/analyses/view_model/reports_cubit.dart';
import 'package:mammo_care/features/auth/model/user_model.dart';
import 'package:mammo_care/features/auth/presentation/screens/forgot_pass_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/login_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/reset_pass_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:mammo_care/features/auth/repository/auth_repository.dart';
import 'package:mammo_care/features/auth/view_model/auth_cubit.dart';
import 'package:mammo_care/features/home/presentation/screens/home_screen.dart';
import 'package:mammo_care/features/home/presentation/screens/upload_document_screen.dart';
import 'package:mammo_care/features/onboarding/view/screens/onboarding_screen.dart';
import 'package:mammo_care/features/profile/model/profile_model.dart';
import 'package:mammo_care/features/profile/repository/profile_repository.dart';
import 'package:mammo_care/features/profile/screens/profile_screen.dart';
import 'package:mammo_care/features/profile/view_model/profile_cubit.dart';
import 'package:mammo_care/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

class _TestAuthRepo extends AuthRepository {
  _TestAuthRepo({this.authed = false});

  bool authed;

  @override
  bool get isAuthenticated => authed;

  @override
  UserModel? get currentUser => authed
      ? const UserModel(
          id: 'test-uid-12345678',
          email: 'nour@mammo.care',
          firstName: 'Nour',
          lastName: 'Hassan',
          fullName: 'Nour Hassan',
        )
      : null;

  @override
  Future<void> signOut() async {
    authed = false;
  }
}

class _TestAnalysisRepo extends AnalysisRepository {
  _TestAnalysisRepo({List<AnalysisModel>? seed})
      : _items = List<AnalysisModel>.from(seed ?? []);

  final List<AnalysisModel> _items;

  @override
  Future<List<AnalysisModel>> getMyAnalyses() async => List.from(_items);

  @override
  Future<AnalysisModel?> getAnalysisById(String analysisId) async {
    for (final item in _items) {
      if (item.id == analysisId) return item;
    }
    return null;
  }

  @override
  Future<AnalysisModel> submitAnalysis({
    required List<PickedUploadFile> files,
    void Function(AnalysisSubmissionStage stage)? onStageChanged,
  }) async {
    return AnalysisModel(
      id: 'new-1',
      userId: 'test-uid-12345678',
      status: AnalysisStatus.completed,
      result: const {'predicted_birads': '1', 'confidence': 'high'},
      aiModelVersion: 'gemini-3.1-flash-lite',
      createdAt: DateTime.now(),
      completedAt: DateTime.now(),
    );
  }

  @override
  Future<String> createSignedFileUrl(String storagePath) async =>
      'https://example.invalid/$storagePath';
}

class _TestProfileRepo extends ProfileRepository {
  @override
  Future<ProfileModel> getProfile() async => ProfileModel(
        id: 'test-uid-12345678',
        email: 'nour@mammo.care',
        firstName: 'نور',
        lastName: 'حسن',
        fullName: 'نور حسن',
        phone: '01012345678',
        dateOfBirth: DateTime(1994, 4, 15),
      );
}

List<AnalysisModel> _seedReports() => [
      AnalysisModel(
        id: 'r-normal',
        userId: 'test-uid-12345678',
        status: AnalysisStatus.completed,
        result: const {
          'predicted_birads': '1',
          'confidence': 'high',
          'insufficient_evidence': false,
          'model': 'gemini-3.1-flash-lite',
        },
        createdAt: DateTime(2026, 12, 20, 10),
        files: const [
          AnalysisFileModel(
            id: 'f1',
            analysisId: 'r-normal',
            storagePath: 'u/r/cc.jpg',
            fileName: 'cc_view.jpg',
            mimeType: 'image/jpeg',
            fileExtension: 'jpg',
            fileSize: 35840,
          ),
        ],
      ),
      AnalysisModel(
        id: 'r-action',
        userId: 'test-uid-12345678',
        status: AnalysisStatus.completed,
        result: const {
          'predicted_birads': '4',
          'confidence': 'high',
          'reason': 'Focal density observed; specialist follow-up recommended.',
          'insufficient_evidence': false,
        },
        createdAt: DateTime(2026, 12, 21, 14),
        files: const [
          AnalysisFileModel(
            id: 'f2',
            analysisId: 'r-action',
            storagePath: 'u/r2/mlo.jpg',
            fileName: 'mlo_view.jpg',
            mimeType: 'image/jpeg',
            fileExtension: 'jpg',
            fileSize: 42000,
          ),
          AnalysisFileModel(
            id: 'f3',
            analysisId: 'r-action',
            storagePath: 'u/r2/notes.pdf',
            fileName: 'clinical_report.pdf',
            mimeType: 'application/pdf',
            fileExtension: 'pdf',
            fileSize: 120000,
          ),
        ],
      ),
      AnalysisModel(
        id: 'r-rejected',
        userId: 'test-uid-12345678',
        status: AnalysisStatus.rejected,
        errorMessage: 'Insufficient diagnostic tissue visible.',
        createdAt: DateTime(2026, 12, 22, 8),
      ),
    ];

Widget _buildScreenHarness({
  required Widget child,
  required AuthCubit authCubit,
  required ReportsCubit reportsCubit,
  required ProfileCubit profileCubit,
  Locale locale = const Locale('en'),
  bool dark = false,
}) {
  final isArabic = locale.languageCode == 'ar';
  return MultiBlocProvider(
    providers: [
      BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
      BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      BlocProvider<AuthCubit>.value(value: authCubit),
      BlocProvider<ReportsCubit>.value(value: reportsCubit),
      BlocProvider<ProfileCubit>.value(value: profileCubit),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      enableScaleWH: () => ScreenUtil().screenWidth < 600,
      enableScaleText: () => ScreenUtil().screenWidth < 600,
      builder: (context, _) => MaterialApp(
        theme: dark
            ? AppTheme.dark(isArabic: isArabic)
            : AppTheme.light(isArabic: isArabic),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Security & Environment Configuration Tests', () {
    test('No hardcoded Supabase credentials or AI URL shipped by default', () {
      expect(SupabaseConfig.supabaseUrl, isEmpty);
      expect(SupabaseConfig.publishableKey, isEmpty);
      expect(SupabaseConfig.isConfigured, isFalse);
      expect(SupabaseConfig.isInitialized, isFalse);
      expect(() => SupabaseConfig.client, throwsStateError);
      expect(AppConstants.aiApiBaseUrl, isEmpty);
      expect(
        () => AiServiceFactory.create().analyzeFiles([
          PickedUploadFile(
            name: 'cc.png',
            bytes: Uint8List.fromList([1]),
            size: 1,
            viewRole: 'cc',
          ),
          PickedUploadFile(
            name: 'mlo.png',
            bytes: Uint8List.fromList([1]),
            size: 1,
            viewRole: 'mlo',
          ),
        ]),
        throwsStateError,
      );
    });

    test('AppErrorFormatter translates errors cleanly in Arabic & English', () {
      final corsErr = Exception(
        'Could not reach AI API from Web browser (check CORS).',
      );
      expect(
        AppErrorFormatter.format(corsErr, isArabic: true),
        contains('CORS'),
      );
      expect(
        AppErrorFormatter.format(corsErr, isArabic: true),
        contains('تعذر الوصول'),
      );
      expect(
        AppErrorFormatter.format(corsErr, isArabic: false),
        contains('Web browser'),
      );

      final timeoutErr = Exception('AI server request timed out.');
      expect(
        AppErrorFormatter.format(timeoutErr, isArabic: true),
        contains('انتهت مهلة'),
      );

      final envErr = StateError('Supabase is not initialized.');
      expect(
        AppErrorFormatter.format(envErr, isArabic: true),
        contains('.env.json'),
      );
      expect(
        AppErrorFormatter.format(envErr, isArabic: false),
        contains('.env.json'),
      );

      final authErr = Exception('Please sign in to access your analyses.');
      expect(
        AppErrorFormatter.format(authErr, isArabic: true),
        contains('تسجيل الدخول'),
      );
    });

    test('AppTextStyles uses Cairo with zero letterSpacing in Arabic mode', () {
      final ar = AppTextStyles.build(
        textPrimary: Colors.black,
        textSecondary: Colors.grey,
        textHint: Colors.grey,
        isArabic: true,
      );
      expect(ar.heading1.fontFamily, 'Cairo');
      expect(ar.heading1.letterSpacing, 0.0);
      expect(ar.bodyMedium.fontFamily, 'Cairo');
      expect(ar.buttonText.fontFamily, 'Cairo');
      expect(ar.badgeText.fontFamily, 'Cairo');
      expect(ar.brandName.fontFamily, 'Cairo');
      expect(ar.inputLabel.fontFamily, 'Cairo');
    });
  });

  group('Route Protection (GoRouter Auth Guard) Tests', () {
    testWidgets('Unauthenticated deep-links redirect to /login on Web',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        AppRouter.router.go(AppRoutes.splash);
      });

      final unauthed = AuthCubit(authRepository: _TestAuthRepo(authed: false))
        ..checkAuthStatus();
      final reportsCubit = ReportsCubit(repository: _TestAnalysisRepo());
      final profileCubit = ProfileCubit(repository: _TestProfileRepo());
      addTearDown(() async {
        await unauthed.close();
        await reportsCubit.close();
        await profileCubit.close();
      });

      for (final protectedPath in [
        AppRoutes.home,
        AppRoutes.scan,
        AppRoutes.reports,
        '${AppRoutes.reports}/r-normal',
        AppRoutes.profile,
      ]) {
        AppRouter.router.go(protectedPath);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
              BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
              BlocProvider<AuthCubit>.value(value: unauthed),
              BlocProvider<ReportsCubit>.value(value: reportsCubit),
              BlocProvider<ProfileCubit>.value(value: profileCubit),
            ],
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp.router(
                theme: AppTheme.light(),
                routerConfig: AppRouter.router,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(LogInScreen),
          findsOneWidget,
          reason: '$protectedPath must redirect to LogInScreen when signed out',
        );
      }
    });
  });

  group('Bilingual (AR/EN), Theme & Web/Mobile Overflow Verification', () {
    late AuthCubit authCubit;
    late ReportsCubit reportsCubit;
    late ProfileCubit profileCubit;
    late _TestAnalysisRepo analysisRepo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      authCubit = AuthCubit(authRepository: _TestAuthRepo(authed: true))
        ..checkAuthStatus();
      analysisRepo = _TestAnalysisRepo(seed: _seedReports());
      reportsCubit = ReportsCubit(repository: analysisRepo);
      profileCubit = ProfileCubit(repository: _TestProfileRepo());
      await reportsCubit.loadReports();
      await profileCubit.loadProfile();
    });

    tearDown(() async {
      await authCubit.close();
      await reportsCubit.close();
      await profileCubit.close();
    });

    testWidgets(
        'All authenticated & auth screens render without overflow in Arabic RTL & Dark Mode on Web (1440x900) and Mobile (390x844)',
        (tester) async {
      final viewports = [
        const Size(1440, 900),
        const Size(390, 844),
      ];

      for (final size in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        for (final locale in [const Locale('ar'), const Locale('en')]) {
          final isAr = locale.languageCode == 'ar';
          final screens = <Widget>[
            const OnboardingScreen(),
            const LogInScreen(),
            const SignUpScreen(),
            const ForgotPassScreen(),
            const ResetPassScreen(),
            const HomeScreen(),
            UploadDocumentScreen(repository: analysisRepo),
            const ReportsScreen(),
            AnalysisResultScreen(
              analysisId: 'r-action',
              initialAnalysis: analysisRepo._items[1],
              repository: analysisRepo,
            ),
            const ProfileScreen(),
          ];

          for (final screen in screens) {
            await tester.pumpWidget(
              _buildScreenHarness(
                child: screen,
                authCubit: authCubit,
                reportsCubit: reportsCubit,
                profileCubit: profileCubit,
                locale: locale,
                dark: isAr, // test Dark theme alongside Arabic too!
              ),
            );
            await tester.pumpAndSettle();

            final dynamic exception = tester.takeException();
            expect(
              exception,
              isNull,
              reason:
                  'Unexpected error/overflow on ${screen.runtimeType} (${locale.languageCode}, ${size.width}x${size.height}): $exception',
            );
          }
        }
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('WebTopNavBar supports live language switch EN <-> AR cleanly',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        AppRouter.router.go(AppRoutes.splash);
      });

      final localeCubit = LocaleCubit();
      addTearDown(localeCubit.close);

      AppRouter.router.go(AppRoutes.home);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocaleCubit>.value(value: localeCubit),
            BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<ReportsCubit>.value(value: reportsCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
          ],
          child: BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) => ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp.router(
                theme: AppTheme.light(isArabic: locale.languageCode == 'ar'),
                locale: locale,
                routerConfig: AppRouter.router,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // English mode shows 'عربي' toggle & 'Home', 'Scan', 'Reports', 'Profile'
      expect(find.text('عربي'), findsOneWidget);
      expect(find.text('Scan'), findsOneWidget);

      // Tap toggle -> switches to Arabic RTL
      await tester.tap(find.text('عربي'));
      await tester.pumpAndSettle();

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('مامو كير'), findsOneWidget);
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('فحص'), findsOneWidget);
      expect(find.text('التقارير'), findsOneWidget);
      expect(find.text('حسابي'), findsOneWidget);
    });
  });

  group('Arabic Localization Completeness & Leakage Prevention', () {
    test('AnalysisResultDetails never leaks English API reason into Arabic UI',
        () {
      final birads = AnalysisResultDetails.fromJson(const {
        'predicted_birads': '4',
        'confidence': 'high',
        'reason': 'Focal density observed; specialist follow-up recommended.',
        'insufficient_evidence': false,
      });
      expect(birads.summary(true), isNot(contains('Focal density')));
      expect(birads.findings(true).join(' '), isNot(contains('Focal density')));

      final rejected = AnalysisResultDetails.fromJson(
        const {
          'predicted_birads': '1',
          'confidence': 'low',
          'reason': 'Blank test images contain insufficient diagnostic tissue.',
          'insufficient_evidence': true,
        },
        status: AnalysisStatus.rejected,
      );
      expect(rejected.summary(true), isNot(contains('Blank test')));
      expect(rejected.findings(true).join(' '), isNot(contains('Blank test')));
    });

    test('AuthRepository & AppErrorFormatter localize unhandled English errors cleanly in Arabic',
        () {
      expect(
        AuthRepository.formatErrorMessage(
          const AuthException('Email not confirmed'),
          isArabic: true,
        ),
        contains('تأكيد بريدك'),
      );
      expect(
        AuthRepository.formatErrorMessage(
          const AuthException('Unexpected provider failure'),
          isArabic: true,
        ),
        isNot(contains('Unexpected')),
      );
      expect(
        AppErrorFormatter.format(
          Exception('AI API returned HTTP 422.'),
          isArabic: true,
        ),
        contains('422'),
      );
      expect(
        AppErrorFormatter.format(
          Exception('Some raw internal exception'),
          isArabic: true,
        ),
        isNot(contains('Some raw internal')),
      );
    });

    testWidgets(
        'LogInScreen validation errors re-translate immediately when switching EN -> AR',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final localeCubit = LocaleCubit();
      final unauthed = AuthCubit(authRepository: _TestAuthRepo(authed: false));
      final reportsCubit = ReportsCubit(repository: _TestAnalysisRepo());
      final profileCubit = ProfileCubit(repository: _TestProfileRepo());
      addTearDown(() async {
        await localeCubit.close();
        await unauthed.close();
        await reportsCubit.close();
        await profileCubit.close();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocaleCubit>.value(value: localeCubit),
            BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
            BlocProvider<AuthCubit>.value(value: unauthed),
            BlocProvider<ReportsCubit>.value(value: reportsCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
          ],
          child: BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) => ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp(
                theme: AppTheme.light(isArabic: locale.languageCode == 'ar'),
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const LogInScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsNWidgets(2));

      await tester.tap(find.text('عربي'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNothing);
      expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
    });
  });

  group('PickedUploadFile Binary Handling', () {
    test('Detects DICOM, PDF, and image formats safely from bytes & extension',
        () {
      final dicom = PickedUploadFile(
        name: 'scan01.dcm',
        bytes: Uint8List.fromList([1, 2, 3]),
        size: 3,
        extension: 'dcm',
      );
      expect(dicom.isDicom, isTrue);
      expect(dicom.isImage, isFalse);
      expect(dicom.resolvedExtension, 'dcm');

      final pdf = PickedUploadFile(
        name: 'report.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
        size: 3,
        mimeType: 'application/pdf',
      );
      expect(pdf.isPdf, isTrue);
      expect(pdf.resolvedExtension, 'pdf');
    });
  });
}
