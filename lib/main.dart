import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/config/supabase_config.dart';
import 'core/localization/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/utils/context_ext.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/analyses/view_model/reports_cubit.dart';
import 'features/auth/view_model/auth_cubit.dart';
import 'features/profile/view_model/profile_cubit.dart';
import 'l10n/app_localizations.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Supabase if credentials are provided via dart-define
  try {
    if (SupabaseConfig.supabaseUrl.isNotEmpty &&
        SupabaseConfig.publishableKey.isNotEmpty) {
      await SupabaseConfig.initSupabase();
    }
  } catch (e) {
    debugPrint('Supabase initialization deferred: $e');
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  static bool _shouldScale() {
    try {
      return ScreenUtil().screenWidth < 600;
    } catch (_) {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(),
        ),
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit()..checkAuthStatus(),
        ),
        BlocProvider<ReportsCubit>(
          create: (_) => ReportsCubit(),
        ),
        BlocProvider<ProfileCubit>(
          create: (_) => ProfileCubit(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              final isArabic = locale.languageCode == 'ar';

              return ScreenUtilInit(
                designSize: const Size(390, 844),
                minTextAdapt: true,
                splitScreenMode: true,
                ensureScreenSize: true,
                enableScaleWH: _shouldScale,
                enableScaleText: _shouldScale,
                fontSizeResolver: (fontSize, instance) {
                  if (instance.screenWidth >= 600) {
                    return fontSize.toDouble();
                  }
                  final scale = instance.scaleWidth.clamp(0.85, 1.15);
                  return fontSize * scale;
                },
                builder: (context, child) {
                  return MaterialApp.router(
                    onGenerateTitle: (context) => context.l10n.appName,
                    debugShowCheckedModeBanner: false,
                    scrollBehavior: const AppScrollBehavior(),
                    routerConfig: AppRouter.router,
                    theme: AppTheme.light(isArabic: isArabic),
                    darkTheme: AppTheme.dark(isArabic: isArabic),
                    themeMode: themeMode,
                    locale: locale,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
