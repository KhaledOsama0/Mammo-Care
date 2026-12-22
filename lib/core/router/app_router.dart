import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/analyses/model/analysis_model.dart';
import '../../features/analyses/presentation/screens/analysis_result_screen.dart';
import '../../features/analyses/presentation/screens/reports_screen.dart';
import '../../features/auth/presentation/screens/forgot_pass_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_pass_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/view_model/auth_cubit.dart';
import '../../features/auth/view_model/auth_state.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/upload_document_screen.dart';
import '../../features/onboarding/view/screens/onboarding_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/splash/view/screens/splash_screen.dart';
import '../widgets/main_shell_scaffold.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

class AppRouter {
  static bool _isProtectedLocation(String location) {
    return location == AppRoutes.home ||
        location == AppRoutes.scan ||
        location == AppRoutes.profile ||
        location == AppRoutes.reports ||
        location.startsWith('${AppRoutes.reports}/');
  }

  static String? handleRedirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;

    bool isAuthed = false;
    try {
      final authCubit = context.read<AuthCubit>();
      isAuthed = authCubit.isAuthenticated || authCubit.state is Authenticated;
    } catch (_) {
      isAuthed = false;
    }

    if (_isProtectedLocation(location) && !isAuthed) {
      return AppRoutes.login;
    }

    if (isAuthed &&
        (location == AppRoutes.login || location == AppRoutes.register)) {
      return AppRoutes.home;
    }

    return null;
  }

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    redirect: handleRedirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LogInScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPassScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: 'resetPassword',
        builder: (context, state) => const ResetPassScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.scan,
                name: 'scan',
                builder: (context, state) => const UploadDocumentScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                name: 'reports',
                builder: (context, state) => const ReportsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: 'analysisResult',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      final extra = state.extra;
                      return AnalysisResultScreen(
                        analysisId: id,
                        initialAnalysis: extra is AnalysisModel ? extra : null,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
