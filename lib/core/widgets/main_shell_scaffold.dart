import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/analyses/view_model/reports_cubit.dart';
import '../../features/auth/view_model/auth_cubit.dart';
import '../../features/auth/view_model/auth_state.dart';
import '../../features/profile/view_model/profile_cubit.dart';
import '../localization/locale_cubit.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/theme_cubit.dart';
import '../utils/context_ext.dart';

/// Inherited scope so tab screens know when the shell renders a unified Web
/// top navigation bar and can hide their redundant inner AppBar.
class MainShellScope extends InheritedWidget {
  const MainShellScope({
    super.key,
    required this.usingTopNav,
    required super.child,
  });

  final bool usingTopNav;

  static bool hasTopNav(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MainShellScope>()
            ?.usingTopNav ??
        false;
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) =>
      usingTopNav != oldWidget.usingTopNav;
}

/// Responsive shell scaffold providing a clean Top Navigation Bar on Web and
/// Tablet viewports (`>= 600px`) and a BottomNavigationBar on Mobile (`< 600px`).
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
      final isArabic = context.read<LocaleCubit>().isArabic;
      context.read<ReportsCubit>().loadReports(isArabic: isArabic);
      context.read<ProfileCubit>().loadProfile(isArabic: isArabic);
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
    final l10n = context.l10n;
    final useTopNav = context.screenWidth >= 600;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated && context.mounted) {
          context.read<ReportsCubit>().reset();
          context.read<ProfileCubit>().reset();
          context.go(AppRoutes.login);
        } else if (state is Authenticated && context.mounted) {
          final isArabic = context.read<LocaleCubit>().isArabic;
          context.read<ReportsCubit>().loadReports(isArabic: isArabic);
          context.read<ProfileCubit>().loadProfile(isArabic: isArabic);
        }
      },
      child: MainShellScope(
        usingTopNav: useTopNav,
        child: useTopNav
            ? Scaffold(
                backgroundColor: colors.surfaceVariant,
                body: Column(
                  children: [
                    _WebTopNavBar(
                      currentIndex: widget.navigationShell.currentIndex,
                      onSelect: _onDestinationSelected,
                    ),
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
      ),
    );
  }
}

class _WebTopNavBar extends StatelessWidget {
  const _WebTopNavBar({
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final width = context.screenWidth;
    final showBrandText = width >= 840;
    final showAvatarChip = width >= 720;
    final compactNav = width < 840;

    final authUser = context.select<AuthCubit, String>((cubit) {
      final state = cubit.state;
      final user = state is Authenticated ? state.user : cubit.currentUser;
      return user?.displayName ?? '';
    });
    final profileName = context.select<ProfileCubit, String?>((cubit) {
      return cubit.state.profile?.displayName;
    });
    final effectiveName =
        (profileName != null && profileName.isNotEmpty) ? profileName : authUser;
    final initial =
        effectiveName.isNotEmpty ? effectiveName[0].toUpperCase() : 'M';

    final navItems = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      (
        icon: Icons.document_scanner_outlined,
        activeIcon: Icons.document_scanner_rounded,
        label: l10n.navScan,
      ),
      (
        icon: Icons.description_outlined,
        activeIcon: Icons.description_rounded,
        label: l10n.navReports,
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: l10n.navProfile,
      ),
    ];

    return Container(
      key: const Key('web_top_nav'),
      height: 68,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.navBackground,
        border: Border(bottom: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compactNav ? 14 : 24),
            child: Row(
              children: [
                // Brand
                InkWell(
                  onTap: () => onSelect(0),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: colors.secondary.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(
                            'assets/images/logos/mammo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/logos/logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.favorite_rounded,
                                color: colors.primary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (showBrandText) ...[
                          const SizedBox(width: 10),
                          Text(
                            l10n.appName,
                            style: styles.heading3.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Center Navigation Pills
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(navItems.length, (index) {
                          final item = navItems[index];
                          final isSelected = currentIndex == index;
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: compactNav ? 2 : 4,
                            ),
                            child: _TopNavPill(
                              icon: isSelected ? item.activeIcon : item.icon,
                              label: item.label,
                              isSelected: isSelected,
                              compact: compactNav,
                              onTap: () => onSelect(index),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Right Utilities (Language, Theme, Avatar)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => context.read<LocaleCubit>().toggleLocale(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colors.border.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.language_rounded,
                              size: 15,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              context.isRtl ? 'EN' : 'عربي',
                              style: styles.labelMedium.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: Icon(
                        context.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                      tooltip: l10n.themeTitle,
                      onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                    ),
                    if (showAvatarChip) ...[
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => onSelect(3),
                        borderRadius: BorderRadius.circular(20),
                        child: Tooltip(
                          message: l10n.navProfile,
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: currentIndex == 3
                                ? colors.primary
                                : colors.primary.withValues(alpha: 0.14),
                            child: Text(
                              initial,
                              style: styles.labelMedium.copyWith(
                                color: currentIndex == 3
                                    ? colors.onPrimary
                                    : colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNavPill extends StatelessWidget {
  const _TopNavPill({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: colors.primary.withValues(alpha: 0.06),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? colors.navActive : colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: styles.labelMedium.copyWith(
                  color: isSelected ? colors.navActive : colors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
