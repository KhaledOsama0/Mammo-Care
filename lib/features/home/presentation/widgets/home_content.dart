import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../analyses/presentation/widgets/result_tone_badge.dart';
import '../../../analyses/view_model/reports_cubit.dart';
import '../../../analyses/view_model/reports_state.dart';
import 'care_plan_card.dart';
import 'quick_actions_section.dart';
import 'sign_out_button.dart';
import 'welcome_user_card.dart';

/// Scrollable body of the home screen: welcome card, quick actions,
/// recent screenings preview, care plan card and the sign-out button.
class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.displayName,
    required this.email,
  });

  final String displayName;
  final String email;

  @override
  Widget build(BuildContext context) {
    final isDesktopOrWeb = context.isDesktopOrWeb;
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isArabic = context.isRtl;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktopOrWeb ? 32 : 20.w,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WelcomeUserCard(displayName: displayName, email: email),
          SizedBox(height: 24.h),
          const QuickActionsSection(),
          BlocBuilder<ReportsCubit, ReportsState>(
            builder: (context, state) {
              if (state.analyses.isEmpty) return const SizedBox.shrink();
              final recent = state.analyses.take(2).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recentResults(state.analyses.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styles.heading4.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.reports),
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(l10n.seeAll),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...recent.map((item) {
                    final details = item.details;
                    final formattedDate =
                        DateFormat.yMMMd(isArabic ? 'ar' : 'en')
                            .format(item.displayDate.toLocal());
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => context.push(
                          '${AppRoutes.reports}/${item.id}',
                          extra: item,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colors.border.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ResultToneBadge(
                                      tone: details.tone,
                                      isArabic: isArabic,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      details.label(isArabic),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: styles.labelLarge
                                          .copyWith(color: colors.textPrimary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$formattedDate · ${l10n.filesCount(item.files.length)}',
                                      style: styles.caption.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isArabic
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                color: colors.textHint,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
          SizedBox(height: 20.h),
          const CarePlanCard(),
          SizedBox(height: 28.h),
          const SignOutButton(),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
