import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../analyses/model/picked_upload_file.dart';

class PickedFileCard extends StatelessWidget {
  const PickedFileCard({
    super.key,
    required this.file,
    required this.onRemove,
    this.enabled = true,
  });

  final PickedUploadFile file;
  final VoidCallback onRemove;
  final bool enabled;

  IconData _resolveIcon() {
    if (file.isImage) return Icons.image_rounded;
    if (file.isPdf) return Icons.picture_as_pdf_rounded;
    if (file.isDicom) return Icons.medical_information_rounded;
    return Icons.insert_drive_file_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final ext = file.resolvedExtension.toUpperCase();

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: file.isImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      file.bytes,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        _resolveIcon(),
                        color: colors.secondary,
                        size: 24,
                      ),
                    ),
                  )
                : Icon(
                    _resolveIcon(),
                    color: colors.primary,
                    size: 24,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.labelLarge.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (ext.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ext,
                          style: styles.labelSmall.copyWith(
                            fontSize: 10,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        '${file.formattedSize} · ${l10n.readyToUpload}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.caption
                            .copyWith(color: colors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: enabled ? onRemove : null,
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: enabled ? colors.textSecondary : colors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
