import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/main_shell_scaffold.dart';
import '../../../auth/view_model/auth_cubit.dart';
import '../../../auth/view_model/auth_state.dart';
import '../../../profile/view_model/profile_cubit.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_content.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final hasTopNav = MainShellScope.hasTopNav(context);
    final isWide = context.screenWidth >= 600;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final authCubit = context.read<AuthCubit>();
        final user =
            authState is Authenticated ? authState.user : authCubit.currentUser;
        final profileState = context.watch<ProfileCubit>().state;
        final displayName = profileState.profile?.displayName ??
            user?.displayName ??
            l10n.welcomeBack;
        final email = profileState.profile?.email ?? user?.email ?? '';

        return Scaffold(
          backgroundColor: isWide ? colors.surfaceVariant : colors.background,
          appBar: hasTopNav ? null : const HomeAppBar(),
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 780 : 600),
              child: HomeContent(displayName: displayName, email: email),
            ),
          ),
        );
      },
    );
  }
}
