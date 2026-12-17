import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/context_ext.dart';
import '../../features/analyses/view_model/reports_cubit.dart';
import '../../features/auth/view_model/auth_cubit.dart';
import '../../features/auth/view_model/auth_state.dart';
import '../../features/profile/view_model/profile_cubit.dart';

/// Responsive shell scaffold providing bottom navigation on Mobile and a
/// NavigationRail on wider Web/Desktop viewports.
class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  @override
  void initState() {
    super.initState();
    final authCubit = context.read<AuthCubit>();
    if (authCubit.isAuthenticated) {
      context.read<ReportsCubit>().loadReports();
      context.read<ProfileCubit>().loadProfile();
    }
  }

  void _onDestinationSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isWide = context.screenWidth >= 800;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated && context.mounted) {
          context.read<ReportsCubit>().reset();
          context.read<ProfileCubit>().reset();
          context.go(AppRoutes.login);
        } else if (state is Authenticated && context.mounted) {
          context.read<ReportsCubit>().loadReports();
          context.read<ProfileCubit>().loadProfile();
        }
      },
      child: isWide
          ? Scaffold(
              backgroundColor: colors.surfaceVariant,
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: widget.navigationShell.currentIndex,
                    onDestinationSelected: _onDestinationSelected,
                    backgroundColor: colors.navBackground,
                    indicatorColor: colors.primary.withValues(alpha: 0.14),
                    selectedIconTheme: IconThemeData(color: colors.navActive),
                    unselectedIconTheme:
                        IconThemeData(color: colors.navInactive),
                    selectedLabelTextStyle: styles.navLabel.copyWith(
                      color: colors.navActive,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelTextStyle: styles.navLabel.copyWith(
                      color: colors.navInactive,
                    ),
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            colors.secondary.withValues(alpha: 0.25),
                        child: Icon(
                          Icons.favorite_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: const Icon(Icons.home_rounded),
                        label: Text(l10n.navHome),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.document_scanner_outlined),
                        selectedIcon: const Icon(Icons.document_scanner_rounded),
                        label: Text(l10n.navScan),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.description_outlined),
                        selectedIcon: const Icon(Icons.description_rounded),
                        label: Text(l10n.navReports),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.person_outline_rounded),
                        selectedIcon: const Icon(Icons.person_rounded),
                        label: Text(l10n.navProfile),
                      ),
                    ],
                  ),
                  VerticalDivider(width: 1, color: colors.border),
                  Expanded(child: widget.navigationShell),
                ],
              ),
            )
          : Scaffold(
              body: widget.navigationShell,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.border)),
                ),
                child: BottomNavigationBar(
                  currentIndex: widget.navigationShell.currentIndex,
                  onTap: _onDestinationSelected,
                  items: [
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.home_outlined),
                      activeIcon: const Icon(Icons.home_rounded),
                      label: l10n.navHome,
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.document_scanner_outlined),
                      activeIcon: const Icon(Icons.document_scanner_rounded),
                      label: l10n.navScan,
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.description_outlined),
                      activeIcon: const Icon(Icons.description_rounded),
                      label: l10n.navReports,
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.person_outline_rounded),
                      activeIcon: const Icon(Icons.person_rounded),
                      label: l10n.navProfile,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
