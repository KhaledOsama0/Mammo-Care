import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../auth/view_model/auth_cubit.dart';
import '../../../auth/view_model/auth_state.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_content.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final isDesktopOrWeb = context.isDesktopOrWeb;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          context.go(AppRoutes.login);
        }
      },
      builder: (context, state) {
        final authCubit = context.read<AuthCubit>();
        final user = state is Authenticated ? state.user : authCubit.currentUser;
        final displayName = user?.displayName ?? l10n.welcomeBack;
        final email = user?.email ?? '';

        return Scaffold(
          backgroundColor:
              isDesktopOrWeb ? colors.surfaceVariant : colors.background,
          appBar: const HomeAppBar(),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: HomeContent(displayName: displayName, email: email),
            ),
          ),
        );
      },
    );
  }
}
