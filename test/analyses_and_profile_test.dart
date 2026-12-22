import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mammo_care/core/constants/app_constants.dart';
import 'package:mammo_care/core/localization/locale_cubit.dart';
import 'package:mammo_care/core/router/app_router.dart';
import 'package:mammo_care/core/router/app_routes.dart';
import 'package:mammo_care/core/theme/app_theme.dart';
import 'package:mammo_care/core/theme/theme_cubit.dart';
import 'package:mammo_care/features/analyses/service/dio_ai_analysis_service.dart';
import 'package:mammo_care/features/auth/presentation/screens/login_screen.dart';
import 'package:mammo_care/features/onboarding/view_model/onboarding_cubit.dart';
import 'package:mammo_care/features/splash/view_model/splash_cubit.dart';
import 'package:mammo_care/features/splash/view_model/splash_state.dart';
import 'package:mammo_care/features/analyses/model/analysis_file_model.dart';
import 'package:mammo_care/features/analyses/model/analysis_model.dart';
import 'package:mammo_care/features/analyses/model/analysis_result_details.dart';
import 'package:mammo_care/features/analyses/model/analysis_status.dart';
import 'package:mammo_care/features/analyses/model/picked_upload_file.dart';
import 'package:mammo_care/features/analyses/presentation/screens/analysis_result_screen.dart';
import 'package:mammo_care/features/analyses/presentation/screens/reports_screen.dart';
import 'package:mammo_care/features/analyses/repository/analysis_repository.dart';
import 'package:mammo_care/features/analyses/view_model/reports_cubit.dart';
import 'package:mammo_care/features/analyses/view_model/reports_state.dart';
import 'package:mammo_care/features/analyses/view_model/scan_cubit.dart';
import 'package:mammo_care/features/auth/model/user_model.dart';
import 'package:mammo_care/features/auth/repository/auth_repository.dart';
import 'package:mammo_care/features/auth/view_model/auth_cubit.dart';
import 'package:mammo_care/features/home/presentation/screens/upload_document_screen.dart';
import 'package:mammo_care/features/profile/model/profile_model.dart';
import 'package:mammo_care/features/profile/repository/profile_repository.dart';
import 'package:mammo_care/features/profile/screens/profile_screen.dart';
import 'package:mammo_care/features/profile/view_model/profile_cubit.dart';
import 'package:mammo_care/features/profile/view_model/profile_state.dart';
import 'package:mammo_care/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository extends AuthRepository {
  @override
  UserModel? get currentUser => const UserModel(
        id: 'user-1',
        email: 'salma@mammo.care',
        firstName: 'Salma',
        lastName: 'Nabil',
        fullName: 'Salma Nabil',
      );

  @override
  bool get isAuthenticated => true;

  @override
  Future<void> signOut() async {}
}

class _FakeAnalysisRepository extends AnalysisRepository {
  _FakeAnalysisRepository({List<AnalysisModel>? seed})
      : items = List<AnalysisModel>.from(seed ?? []);

  final List<AnalysisModel> items;
  bool shouldFail = false;

  @override
  Future<AnalysisModel> submitAnalysis({
    required List<PickedUploadFile> files,
    void Function(AnalysisSubmissionStage stage)? onStageChanged,
  }) async {
    if (shouldFail) throw Exception('Simulated failure');
    onStageChanged?.call(AnalysisSubmissionStage.analyzing);
    onStageChanged?.call(AnalysisSubmissionStage.uploadingFiles);
    onStageChanged?.call(AnalysisSubmissionStage.savingRecord);

    final created = AnalysisModel(
      id: 'ana-${items.length + 1}',
      userId: 'user-1',
      status: AnalysisStatus.completed,
      result: const {
        'predicted_birads': '2',
        'confidence': 'high',
        'reason': 'Benign calcifications noted.',
        'insufficient_evidence': false,
      },
      aiModelVersion: 'gemini-3.1-flash-lite',
      createdAt: DateTime.now(),
      completedAt: DateTime.now(),
      files: files
          .asMap()
          .entries
          .map(
            (e) => AnalysisFileModel(
              id: 'file-${e.key}',
              analysisId: 'ana-${items.length + 1}',
              storagePath: 'user-1/ana/${e.value.name}',
              fileName: e.value.name,
              mimeType: e.value.mimeType,
              fileExtension: e.value.resolvedExtension,
              fileSize: e.value.size,
            ),
          )
          .toList(),
    );
    items.insert(0, created);
    return created;
  }

  @override
  Future<List<AnalysisModel>> getMyAnalyses() async {
    if (shouldFail) throw Exception('Load error');
    return List<AnalysisModel>.from(items);
  }

  @override
  Future<AnalysisModel?> getAnalysisById(String analysisId) async {
    for (final item in items) {
      if (item.id == analysisId) return item;
    }
    return null;
  }

  @override
  Future<void> deleteAnalysis(AnalysisModel analysis) async {
    items.removeWhere((e) => e.id == analysis.id);
  }

  @override
  Future<String> createSignedFileUrl(String storagePath) async =>
      'https://example.invalid/$storagePath';
}

class _FakeProfileRepository extends ProfileRepository {
  ProfileModel current = const ProfileModel(
    id: 'user-1',
    email: 'salma@mammo.care',
    firstName: 'Salma',
    lastName: 'Nabil',
    fullName: 'Salma Nabil',
    phone: '01001234567',
  );

  @override
  Future<ProfileModel> getProfile() async => current;

  @override
  Future<ProfileModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    DateTime? dateOfBirth,
  }) async {
    current = current.copyWith(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      fullName: '${firstName.trim()} ${lastName.trim()}'.trim(),
      phone: phone?.trim(),
      dateOfBirth: dateOfBirth,
    );
    return current;
  }
}

Widget _wrapTestApp({
  required Widget child,
  required ReportsCubit reportsCubit,
  required ProfileCubit profileCubit,
  required AuthCubit authCubit,
  Locale locale = const Locale('en'),
}) {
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
      minTextAdapt: true,
      builder: (context, _) => MaterialApp(
        theme: AppTheme.light(isArabic: locale.languageCode == 'ar'),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

PickedUploadFile _sampleFile(String name, {int size = 2048, String? ext}) {
  return PickedUploadFile(
    name: name,
    bytes: Uint8List.fromList(List.filled(16, 42)),
    size: size,
    extension: ext ?? name.split('.').last,
    mimeType: name.endsWith('.pdf') ? 'application/pdf' : 'image/jpeg',
  );
}

class _CapturingDioAdapter implements HttpClientAdapter {
  _CapturingDioAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options, String bodyText)
      _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final chunks = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        chunks.addAll(chunk);
      }
    }
    final bodyText = utf8.decode(chunks, allowMalformed: true);
    return _handler(options, bodyText);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DioAiAnalysisService & AnalysisResultDetails Unit Tests', () {
    test('handles minimal {"result": "..."} JSON by enriching details', () {
      final benign = AnalysisResultDetails.fromJson(const {'result': 'Benign'});
      expect(benign.tone, ResultRiskTone.lowConcern);
      expect(benign.biradsCategory, 'BI-RADS 2');
      expect(benign.recommendationsEn, isNotEmpty);
      expect(benign.recommendationsAr, isNotEmpty);

      final normal = AnalysisResultDetails.fromJson(const {'result': 'Normal'});
      expect(normal.tone, ResultRiskTone.normal);
      expect(normal.biradsCategory, 'BI-RADS 1');

      final malignant =
          AnalysisResultDetails.fromJson(const {'result': 'Malignant'});
      expect(malignant.tone, ResultRiskTone.needsAttention);
      expect(malignant.requiresFollowUp, isTrue);
      expect(malignant.biradsCategory, 'BI-RADS 4');
    });

    test('AnalysisModel parses joined analysis_files cleanly', () {
      final model = AnalysisModel.fromJson(const {
        'id': 'a-1',
        'user_id': 'u-1',
        'status': 'completed',
        'result': {'result': 'Normal'},
        'created_at': '2026-12-17T10:00:00Z',
        'analysis_files': [
          {
            'id': 'f-1',
            'analysis_id': 'a-1',
            'storage_path': 'u-1/a-1/scan.dcm',
            'file_name': 'scan.dcm',
            'mime_type': 'application/dicom',
            'file_extension': 'dcm',
            'file_size': 1024 * 1024,
          },
        ],
      });

      expect(model.files.length, 1);
      expect(model.files.first.isDicom, isTrue);
      expect(model.files.first.formattedSize, '1.0 MB');
      expect(model.details.tone, ResultRiskTone.normal);
    });

    test('DioAiAnalysisService sends cc_image & mlo_image via Dio and parses live FastAPI response',
        () async {
      late RequestOptions capturedOptions;
      late String capturedBody;

      final dio = Dio();
      dio.httpClientAdapter = _CapturingDioAdapter((options, bodyText) async {
        capturedOptions = options;
        capturedBody = bodyText;
        final payload = jsonEncode({
          'success': true,
          'predicted_birads': '1',
          'confidence': 'high',
          'reason': 'Blank test images contain insufficient diagnostic tissue.',
          'insufficient_evidence': true,
          'model': 'gemini-3.1-flash-lite',
          'disclaimer': 'Research output only. Not a clinical diagnosis.',
        });
        return ResponseBody.fromString(
          payload,
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });

      final service = DioAiAnalysisService(
        baseUrl: 'https://ai.example.invalid',
        dio: dio,
      );

      final res = await service.analyzeFiles([
        _sampleFile('cc_view.png').copyWith(viewRole: 'cc'),
        _sampleFile('mlo_view.png').copyWith(viewRole: 'mlo'),
      ]);

      expect(capturedOptions.method, 'POST');
      expect(
        capturedOptions.uri.toString(),
        'https://ai.example.invalid/predict',
      );
      expect(capturedOptions.headers['ngrok-skip-browser-warning'], 'true');
      expect(capturedBody, contains('name="cc_image"'));
      expect(capturedBody, contains('name="mlo_image"'));
      expect(res.status, AnalysisStatus.rejected);
      expect(res.aiModelVersion, 'gemini-3.1-flash-lite');

      final parsedDetails = AnalysisResultDetails.fromJson(
        res.result,
        status: res.status,
        errorMessage: res.errorMessage,
      );
      expect(parsedDetails.biradsCategory, 'BI-RADS 1');
      expect(parsedDetails.confidenceText(false), 'High');
      expect(parsedDetails.confidenceText(true), 'عالية');
      expect(parsedDetails.tone, ResultRiskTone.rejected);

      // Verify BI-RADS 2 & 4 mapping when insufficient_evidence is false
      final cat2 = AnalysisResultDetails.fromJson(const {
        'success': true,
        'predicted_birads': '2',
        'confidence': 'medium',
        'reason': 'Benign calcifications noted.',
        'insufficient_evidence': false,
      });
      expect(cat2.tone, ResultRiskTone.lowConcern);
      expect(cat2.confidenceText(false), 'Medium');

      final cat4 = AnalysisResultDetails.fromJson(const {
        'success': true,
        'predicted_birads': '4',
        'confidence': 'high',
        'reason': 'Focal lesion requires biopsy evaluation.',
        'insufficient_evidence': false,
      });
      expect(cat4.tone, ResultRiskTone.needsAttention);
      expect(cat4.requiresFollowUp, isTrue);
    });

    test('DioAiAnalysisService maps FastAPI validation errors cleanly', () async {
      final dio = Dio();
      dio.httpClientAdapter = _CapturingDioAdapter((options, bodyText) async {
        return ResponseBody.fromString(
          jsonEncode({'detail': 'Both cc_image and mlo_image must be valid images.'}),
          422,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });

      final service = DioAiAnalysisService(
        baseUrl: 'https://ai.example.invalid',
        dio: dio,
      );

      expect(
        () => service.analyzeFiles([
          _sampleFile('cc_view.png').copyWith(viewRole: 'cc'),
          _sampleFile('mlo_view.png').copyWith(viewRole: 'mlo'),
        ]),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('Both cc_image and mlo_image'),
          ),
        ),
      );
    });
  });

  group('ScanCubit, ReportsCubit & ProfileCubit Logic Tests', () {
    test('ScanCubit requires CC + MLO, enforces 50 MB limit, and submits all files',
        () async {
      final repo = _FakeAnalysisRepository();
      final cubit = ScanCubit(repository: repo);

      cubit.setCcFile(
        _sampleFile('huge_cc.png', size: 60 * 1024 * 1024),
        fileTooLargeMessage: 'File too large',
      );
      expect(cubit.state.ccFile, isNull);
      expect(cubit.state.errorMessage, contains('File too large'));

      cubit.setCcFile(
        _sampleFile('cc_view.jpg'),
        fileTooLargeMessage: 'File too large',
      );
      expect(cubit.state.canSubmit, isFalse);

      cubit.setMloFile(
        _sampleFile('mlo_view.jpg'),
        fileTooLargeMessage: 'File too large',
      );
      expect(cubit.state.canSubmit, isTrue);

      cubit.addExtraFiles(
        [_sampleFile('lab_report.pdf')],
        fileTooLargeMessage: 'File too large',
      );
      expect(cubit.state.allFiles.length, 3);

      final result = await cubit.submitAnalysis(genericErrorMessage: 'Failed');
      expect(result, isNotNull);
      expect(result!.files.length, 3);
      expect(cubit.state.allFiles, isEmpty);
      await cubit.close();
    });

    test('ReportsCubit computes KPIs, filters, and deletes', () async {
      final now = DateTime.now();
      final repo = _FakeAnalysisRepository(
        seed: [
          AnalysisModel(
            id: '1',
            userId: 'u',
            status: AnalysisStatus.completed,
            result: const {'result': 'Normal'},
            createdAt: now,
          ),
          AnalysisModel(
            id: '2',
            userId: 'u',
            status: AnalysisStatus.completed,
            result: const {'result': 'Malignant'},
            createdAt: now,
          ),
          AnalysisModel(
            id: '3',
            userId: 'u',
            status: AnalysisStatus.rejected,
            errorMessage: 'Blurry file',
            createdAt: now,
          ),
        ],
      );
      final cubit = ReportsCubit(repository: repo);
      await cubit.loadReports();

      expect(cubit.state.totalCount, 3);
      expect(cubit.state.needActionCount, 2);

      cubit.setFilter(ReportsFilter.needsAttention);
      expect(cubit.state.filteredAnalyses.map((e) => e.id), ['2']);

      cubit.setFilter(ReportsFilter.all);
      await cubit.deleteReport(cubit.state.analyses.first);
      expect(cubit.state.totalCount, 2);
      await cubit.close();
    });

    test('ProfileCubit loads and updates profile', () async {
      final repo = _FakeProfileRepository();
      final cubit = ProfileCubit(repository: repo);

      await cubit.loadProfile();
      expect(cubit.state.status, ProfileStatus.loaded);
      expect(cubit.state.profile?.firstName, 'Salma');

      final ok = await cubit.saveProfile(
        firstName: 'Nour',
        lastName: 'Hassan',
        phone: '01234567890',
        dateOfBirth: DateTime(1995, 5, 10),
      );
      expect(ok, isTrue);
      expect(cubit.state.profile?.fullName, 'Nour Hassan');
      expect(cubit.state.profile?.phone, '01234567890');
      await cubit.close();
    });

    test('OnboardingCubit & SplashCubit use SharedPreferences for routing',
        () async {
      SharedPreferences.setMockInitialValues({});

      // 1. Fresh launch -> Onboarding
      final splashFresh = SplashCubit(authRepository: _FakeAuthRepository());
      await splashFresh.init(delay: Duration.zero);
      expect(
        splashFresh.state,
        const SplashNavigating(SplashNavigationTarget.onboarding),
      );
      await splashFresh.close();

      // 2. OnboardingCubit persists onboarding_done = true
      final onboardingCubit = OnboardingCubit();
      await onboardingCubit.completeOnboarding();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AppConstants.onboardingKey), isTrue);
      await onboardingCubit.close();

      // 3. Returning authenticated user -> Home
      final splashAuthed = SplashCubit(authRepository: _FakeAuthRepository());
      await splashAuthed.init(delay: Duration.zero);
      expect(
        splashAuthed.state,
        const SplashNavigating(SplashNavigationTarget.home),
      );
      await splashAuthed.close();

      // 4. Returning unauthenticated user -> Login
      final splashUnauthed = SplashCubit(authRepository: AuthRepository());
      await splashUnauthed.init(delay: Duration.zero);
      expect(
        splashUnauthed.state,
        const SplashNavigating(SplashNavigationTarget.login),
      );
      await splashUnauthed.close();
    });
  });

  group('Responsive UI Tests (Mobile & Web Desktop)', () {
    late AuthCubit authCubit;
    late ReportsCubit reportsCubit;
    late ProfileCubit profileCubit;
    late _FakeAnalysisRepository analysisRepo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      authCubit = AuthCubit(authRepository: _FakeAuthRepository())
        ..checkAuthStatus();
      analysisRepo = _FakeAnalysisRepository(
        seed: [
          AnalysisModel(
            id: 'rep-1',
            userId: 'user-1',
            status: AnalysisStatus.completed,
            result: const {'result': 'Benign'},
            createdAt: DateTime(2026, 12, 17, 12),
            files: const [
              AnalysisFileModel(
                id: 'f-1',
                analysisId: 'rep-1',
                storagePath: 'user-1/rep-1/scan.jpg',
                fileName: 'scan.jpg',
                mimeType: 'image/jpeg',
                fileExtension: 'jpg',
                fileSize: 204800,
              ),
              AnalysisFileModel(
                id: 'f-2',
                analysisId: 'rep-1',
                storagePath: 'user-1/rep-1/report.pdf',
                fileName: 'report.pdf',
                mimeType: 'application/pdf',
                fileExtension: 'pdf',
                fileSize: 512000,
              ),
            ],
          ),
        ],
      );
      reportsCubit = ReportsCubit(repository: analysisRepo);
      profileCubit = ProfileCubit(repository: _FakeProfileRepository());
    });

    tearDown(() async {
      await authCubit.close();
      await reportsCubit.close();
      await profileCubit.close();
    });

    testWidgets('ReportsScreen & AnalysisResultScreen render cleanly on Web',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await reportsCubit.loadReports();

      await tester.pumpWidget(
        _wrapTestApp(
          authCubit: authCubit,
          reportsCubit: reportsCubit,
          profileCubit: profileCubit,
          child: const ReportsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your health history'), findsOneWidget);
      expect(find.text('Benign · Low Concern'), findsOneWidget);

      await tester.pumpWidget(
        _wrapTestApp(
          authCubit: authCubit,
          reportsCubit: reportsCubit,
          profileCubit: profileCubit,
          child: AnalysisResultScreen(
            analysisId: 'rep-1',
            initialAnalysis: analysisRepo.items.first,
            repository: analysisRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Analysis Result'), findsOneWidget);
      expect(find.text('BI-RADS 2'), findsOneWidget);
      expect(find.text('scan.jpg'), findsOneWidget);
      expect(find.text('report.pdf'), findsOneWidget);
    });

    testWidgets('ProfileScreen & UploadDocumentScreen render on Mobile Arabic',
        (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await profileCubit.loadProfile();

      await tester.pumpWidget(
        _wrapTestApp(
          authCubit: authCubit,
          reportsCubit: reportsCubit,
          profileCubit: profileCubit,
          locale: const Locale('ar'),
          child: const ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Salma Nabil'), findsOneWidget);
      expect(find.text('حفظ'), findsOneWidget);

      await tester.pumpWidget(
        _wrapTestApp(
          authCubit: authCubit,
          reportsCubit: reportsCubit,
          profileCubit: profileCubit,
          locale: const Locale('ar'),
          child: UploadDocumentScreen(repository: analysisRepo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('فحص ذكاء اصطناعي جديد'), findsOneWidget);
      expect(find.text('صورة CC (زاوية رأسية)'), findsNWidgets(2));
      expect(find.text('صورة MLO (زاوية مائلة)'), findsNWidgets(2));
      expect(find.text('التقاط صورة'), findsNothing);
      expect(find.text('إضافة ملفات أخرى (PDF، تقارير...)'), findsNothing);
    });

    testWidgets('LogInScreen pre-fills saved email from SharedPreferences',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.lastEmailKey: 'saved@mammo.care',
      });

      final unauthedCubit = AuthCubit(authRepository: AuthRepository());
      await tester.pumpWidget(
        _wrapTestApp(
          authCubit: unauthedCubit,
          reportsCubit: reportsCubit,
          profileCubit: profileCubit,
          child: const LogInScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('saved@mammo.care'), findsOneWidget);
      await unauthedCubit.close();
    });

    testWidgets('MainShellScaffold shows WebTopNavBar on Web/Tablet and BottomBar on Mobile',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        AppRouter.router.go(AppRoutes.splash);
      });

      AppRouter.router.go(AppRoutes.home);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
            BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
            BlocProvider<AuthCubit>.value(value: authCubit),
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

      // Web desktop shows unified top bar with logo image (no heart icon, NavigationRail or BottomNavigationBar)
      expect(find.byKey(const Key('web_top_nav')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('web_top_nav')),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('web_top_nav')),
          matching: find.byIcon(Icons.favorite_rounded),
        ),
        findsNothing,
      );
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(BottomNavigationBar), findsNothing);

      // Tapping Reports in top navbar navigates cleanly to ReportsScreen
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('web_top_nav')),
          matching: find.text('Reports'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ReportsScreen), findsOneWidget);

      // Narrow web/tablet (640x800) still shows top navbar cleanly without overflow
      tester.view.physicalSize = const Size(640, 800);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('web_top_nav')), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);

      // Resize to mobile viewport (< 600) -> switches to BottomNavigationBar
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('web_top_nav')), findsNothing);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });
  });
}
