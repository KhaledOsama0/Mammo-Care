import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../model/analysis_result_details.dart';

/// Shared pill badge styling for AI screening outcomes across Reports and Result screens.
class ResultToneBadge extends StatelessWidget {
  const ResultToneBadge({
    super.key,
    required this.tone,
    required this.isArabic,
    this.customLabel,
  });

  final ResultRiskTone tone;
  final bool isArabic;
  final String? customLabel;

  static ({Color bg, Color fg, IconData icon, String labelEn, String labelAr})
      resolveStyle(AppColors colors, ResultRiskTone tone) {
    switch (tone) {
      case ResultRiskTone.normal:
        return (
          bg: colors.badgeNormal,
          fg: colors.badgeNormalText,
          icon: Icons.verified_rounded,
          labelEn: 'Normal range',
          labelAr: 'ضمن النطاق الطبيعي',
        );
      case ResultRiskTone.lowConcern:
        return (
          bg: colors.badgeLowConcern,
          fg: colors.badgeLowConcernText,
          icon: Icons.check_circle_rounded,
          labelEn: 'Low concern',
          labelAr: 'مخاوف منخفضة',
        );
      case ResultRiskTone.needsAttention:
        return (
          bg: colors.badgeNeedAction,
          fg: colors.badgeNeedActionText,
          icon: Icons.warning_amber_rounded,
          labelEn: 'Need action',
          labelAr: 'يحتاج متابعة',
        );
      case ResultRiskTone.rejected:
        return (
          bg: colors.badgeReviewed,
          fg: colors.badgeReviewedText,
          icon: Icons.info_outline_rounded,
          labelEn: 'Rejected',
          labelAr: 'مرفوض',
        );
      case ResultRiskTone.failed:
        return (
          bg: colors.badgeNeedAction,
          fg: colors.badgeNeedActionText,
          icon: Icons.error_outline_rounded,
          labelEn: 'Failed',
          labelAr: 'فشل',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final style = resolveStyle(colors, tone);
    final label = customLabel ?? (isArabic ? style.labelAr : style.labelEn);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: styles.badgeText.copyWith(color: style.fg),
          ),
        ],
      ),
    );
  }
}
