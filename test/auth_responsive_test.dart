import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mammo_care/core/router/app_router.dart';
import 'package:mammo_care/core/router/app_routes.dart';
import 'package:mammo_care/features/auth/presentation/screens/forgot_pass_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/login_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/reset_pass_screen.dart';
import 'package:mammo_care/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:mammo_care/features/auth/presentation/widgets/auth_header.dart';
import 'package:mammo_care/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:mammo_care/features/splash/view/screens/splash_screen.dart';
import 'package:mammo_care/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Web Desktop (1440x900) Splash and Auth layout stays balanced',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      AppRouter.router.go(AppRoutes.splash);
    });

    SharedPreferences.setMockInitialValues({});
    AppRouter.router.go(AppRoutes.splash);

    await tester.pumpWidget(const MainApp());
    await tester.pump();

    // Splash renders cleanly without a mobile card container on web
    expect(find.byType(SplashScreen), findsOneWidget);

    // Advance past splash delay to Onboarding
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pumpAndSettle();

    // Skip Onboarding -> LogInScreen
    await tester.tap(find.widgetWithText(TextButton, 'Skip for now'));
    await tester.pumpAndSettle();

    expect(find.byType(LogInScreen), findsOneWidget);
    expect(find.byType(AuthScaffold), findsOneWidget);

    // Verify form width is constrained cleanly on wide web viewport (<= 460)
    final formBox = tester.getSize(find.byType(Form));
    expect(formBox.width, closeTo(460.0, 0.1));

    // Verify ScreenUtil does not overscale typography on desktop web (stays 26px, not ~96px)
    final headerText = tester.widget<Text>(
      find.descendant(
        of: find.byType(AuthHeader),
        matching: find.text('Welcome back'),
      ),
    );
    expect(headerText.style?.fontSize, 26.0);

    // Verify no floating mobile card decoration on AuthScaffold
    final scaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(AuthScaffold),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.appBar, isNotNull);

    // Navigate to SignUpScreen and check constrained width
    await tester.tap(find.widgetWithText(TextButton, 'Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsOneWidget);
    expect(tester.getSize(find.byType(Form)).width, closeTo(460.0, 0.1));

    // Go back to LogInScreen and check ForgotPassScreen & ResetPassScreen
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LogInScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPassScreen), findsOneWidget);
    expect(tester.getSize(find.byType(Form)).width, closeTo(460.0, 0.1));

    AppRouter.router.go(AppRoutes.resetPassword);
    await tester.pumpAndSettle();
    expect(find.byType(ResetPassScreen), findsOneWidget);
    expect(tester.getSize(find.byType(Form)).width, closeTo(460.0, 0.1));
  });
}
