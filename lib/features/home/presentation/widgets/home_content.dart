import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/context_ext.dart';
import 'care_plan_card.dart';
import 'quick_actions_section.dart';
import 'sign_out_button.dart';
import 'welcome_user_card.dart';

/// Scrollable body of the home screen: welcome card, quick actions,
/// care plan card and the sign-out button.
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

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktopOrWeb ? 32.w : 20.w,
        vertical: 20.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WelcomeUserCard(displayName: displayName, email: email),
          SizedBox(height: 24.h),
          const QuickActionsSection(),
          SizedBox(height: 28.h),
          const CarePlanCard(),
          SizedBox(height: 32.h),
          const SignOutButton(),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
