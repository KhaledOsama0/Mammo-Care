import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/context_ext.dart';
import 'quick_action_card.dart';

/// "Quick actions" heading plus the two action tiles side by side.
class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quickActions,
          style: styles.heading3.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.camera_alt_rounded,
                title: l10n.uploadDocument,
                color: colors.secondary,
                onTap: () async {
                  final files = await FilePicker.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                  );
                  if (files.isEmpty) return;
                  final file = files.single;
                  debugPrint(
                      'picked: ${file.name} — ${file.lengthSync()} bytes');
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: QuickActionCard(
                icon: Icons.description_rounded,
                title: l10n.viewReports,
                color: colors.primary,
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }
}
