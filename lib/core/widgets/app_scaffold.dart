import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mammo_care/features/auth/presentation/widgets/auth_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/context_ext.dart';

/// Shared responsive scaffold for Auth and detail/form screens.
/// Keeps the same clean design across Mobile and Web without a floating mobile frame,
/// while constraining form width cleanly on wider viewports.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.showBack = false,
    this.showAppBar = true,
    this.onBack,
    this.maxWidth = 460,
    this.backgroundColor,
  });

  final Widget child;
  final bool showBack;
  final bool showAppBar;
  final VoidCallback? onBack;
  final double maxWidth;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final horizontalPadding = context.isMobile ? 28.w : 24.0;
    final verticalPadding = context.isMobile ? 16.h : 28.0;

    return Scaffold(
      backgroundColor: backgroundColor ?? colors.background,
      appBar: showAppBar
          ? AuthAppBar(
              showBack: showBack,
              onBack: onBack,
            )
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight = (constraints.maxHeight - (verticalPadding * 2))
                .clamp(0.0, double.infinity);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
