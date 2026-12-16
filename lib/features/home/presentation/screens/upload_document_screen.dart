import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mammo_care/core/widgets/app_scaffold.dart';
import 'package:mammo_care/features/home/presentation/widgets/drop_zone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/custom_elevated_button.dart';
import '../widgets/picked_file_card.dart';

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  State<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  static const List<String> allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
  static const int maxBytes = 10 * 1024 * 1024;

  PlatformFile? file;
  String? error;
  bool isUploading = false;

  Future<void> pickFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (files.isEmpty) return;
    final file = files.single;

    if ((file.lengthSync() ?? 0) > maxBytes) {
      setState(() {
        this.file = null;
        error = context.l10n.fileTooLarge;
      });
      return;
    }

    setState(() {
      this.file = file;
      error = null;
    });
  }

  void clearFile() {
    setState(() {
      file = null;
      error = null;
    });
  }

  Future<void> upload() async {
    final file = this.file;
    if (file == null) return;

    setState(() => isUploading = true);

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() => isUploading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${file.name} uploaded successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final file = this.file;

    return AppScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8.h),
          Text(
            l10n.uploadDocument,
            style: styles.heading1.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.uploadSubtitle,
            style: styles.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: 24.h),
          if (file == null)
            DropZone(
              label: l10n.chooseFile,
              hint: l10n.chooseFileHint,
              onTap: pickFile,
            )
          else
            PickedFileCard(file: file, onRemove: clearFile),
          if (error != null) ...[
            SizedBox(height: 10.h),
            Text(
              error!,
              style: styles.caption.copyWith(color: colors.error),
            ),
          ],
          SizedBox(height: 18.h),
          Text(
            l10n.disclaimer,
            style: styles.caption.copyWith(color: colors.textHint),
          ),
          SizedBox(height: 30.h),
          CustomElevatedButton(
            label: l10n.uploadFile,
            buttonClr: colors.primary,
            labelClr: colors.onPrimary,
            isLoading: isUploading,
            onpressed: file == null ? null : upload,
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
}
