import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/custom_elevated_button.dart';
import '../../../../core/widgets/main_shell_scaffold.dart';
import '../../../analyses/model/picked_upload_file.dart';
import '../../../analyses/repository/analysis_repository.dart';
import '../../../analyses/view_model/reports_cubit.dart';
import '../../../analyses/view_model/scan_cubit.dart';
import '../../../analyses/view_model/scan_state.dart';
import '../widgets/drop_zone.dart';
import '../widgets/picked_file_card.dart';

class UploadDocumentScreen extends StatelessWidget {
  const UploadDocumentScreen({
    super.key,
    this.showBack = false,
    this.repository,
  });

  final bool showBack;
  final AnalysisRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanCubit(repository: repository),
      child: _UploadDocumentView(showBack: showBack),
    );
  }
}

class _UploadDocumentView extends StatelessWidget {
  const _UploadDocumentView({required this.showBack});

  final bool showBack;

  Future<void> _pickAnyFiles(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<ScanCubit>();

    final picked = await FilePicker.pickFiles(
      type: FileType.any,
    );
    if (picked.isEmpty || !context.mounted) return;

    final converted = <PickedUploadFile>[];
    for (final file in picked) {
      converted.add(await PickedUploadFile.fromPlatformFile(file));
    }

    if (!context.mounted) return;
    cubit.addFiles(
      converted,
      fileTooLargeMessage: l10n.fileTooLarge,
    );
  }

  Future<void> _takePhoto(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<ScanCubit>();

    final picker = ImagePicker();
    final photo = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (photo == null || !context.mounted) return;

    final bytes = await photo.readAsBytes();
    final name = photo.name.isEmpty
        ? 'camera_scan_${DateTime.now().millisecondsSinceEpoch}.jpg'
        : photo.name;

    if (!context.mounted) return;
    cubit.addFiles(
      [
        PickedUploadFile(
          name: name,
          bytes: bytes,
          size: bytes.length,
          extension: name.contains('.') ? name.split('.').last : 'jpg',
          mimeType: photo.mimeType ?? 'image/jpeg',
        ),
      ],
      fileTooLargeMessage: l10n.fileTooLarge,
    );
  }

  String _stageText(BuildContext context, AnalysisSubmissionStage? stage) {
    final l10n = context.l10n;
    switch (stage) {
      case AnalysisSubmissionStage.analyzing:
        return l10n.analyzingFiles;
      case AnalysisSubmissionStage.uploadingFiles:
        return l10n.uploadingFiles;
      case AnalysisSubmissionStage.savingRecord:
        return l10n.savingResult;
      case null:
        return l10n.loading;
    }
  }

  Future<void> _submit(BuildContext context) async {
    final l10n = context.l10n;
    final scanCubit = context.read<ScanCubit>();
    final reportsCubit = context.read<ReportsCubit>();

    final analysis = await scanCubit.submitAnalysis(
      genericErrorMessage: l10n.errorSomethingWrong,
    );
    if (analysis == null || !context.mounted) return;

    reportsCubit.prependAnalysis(analysis);
    context.push('${AppRoutes.reports}/${analysis.id}', extra: analysis);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isMockAi = AppConstants.aiApiBaseUrl.trim().isEmpty;
    final hasTopNav = MainShellScope.hasTopNav(context);

    return AppScaffold(
      showBack: showBack,
      showAppBar: !hasTopNav,
      backgroundColor: hasTopNav ? colors.surfaceVariant : null,
      maxWidth: 680,
      child: BlocBuilder<ScanCubit, ScanState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                l10n.aiScanTitle,
                style: styles.heading1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.uploadSubtitle,
                style: styles.bodyMedium.copyWith(color: colors.textSecondary),
              ),
              if (isMockAi) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.mockModeBanner,
                          style: styles.caption.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (state.files.isEmpty)
                DropZone(
                  label: l10n.chooseFile,
                  hint: l10n.chooseFileHint,
                  onTap: () => _pickAnyFiles(context),
                )
              else ...[
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.files.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return PickedFileCard(
                      file: state.files[index],
                      enabled: !state.isSubmitting,
                      onRemove: () =>
                          context.read<ScanCubit>().removeFileAt(index),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () => _pickAnyFiles(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.chooseDifferentFile),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                    if (!kIsWeb)
                      OutlinedButton.icon(
                        onPressed: state.isSubmitting
                            ? null
                            : () => _takePhoto(context),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: Text(l10n.takePhoto),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (!kIsWeb && state.files.isEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: state.isSubmitting
                      ? null
                      : () => _takePhoto(context),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: Text(l10n.takePhoto),
                ),
              ],
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.badgeNeedAction,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.errorMessage!,
                    style: styles.bodySmall.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (state.isSubmitting) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _stageText(context, state.stage),
                          style: styles.bodyMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                l10n.disclaimer,
                style: styles.caption.copyWith(color: colors.textHint),
              ),
              const SizedBox(height: 24),
              CustomElevatedButton(
                label: l10n.uploadFile,
                buttonClr: colors.primary,
                labelClr: colors.onPrimary,
                isLoading: state.isSubmitting,
                onpressed: state.canSubmit ? () => _submit(context) : null,
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}
