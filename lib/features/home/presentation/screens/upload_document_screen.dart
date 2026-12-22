import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_error_formatter.dart';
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

  Future<void> _pickSingleView(
    BuildContext context, {
    required bool isCc,
  }) async {
    final l10n = context.l10n;
    final cubit = context.read<ScanCubit>();

    final picked = await FilePicker.pickFile(type: FileType.image);
    if (picked == null || !context.mounted) return;

    final converted = await PickedUploadFile.fromPlatformFile(
      picked,
      viewRole: isCc ? 'cc' : 'mlo',
    );
    if (!context.mounted) return;

    if (isCc) {
      cubit.setCcFile(converted, fileTooLargeMessage: l10n.fileTooLarge);
    } else {
      cubit.setMloFile(converted, fileTooLargeMessage: l10n.fileTooLarge);
    }
  }

  Future<void> _pickExtraFiles(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<ScanCubit>();

    final picked = await FilePicker.pickFiles(type: FileType.any);
    if (picked.isEmpty || !context.mounted) return;

    final converted = <PickedUploadFile>[];
    for (final file in picked) {
      converted.add(await PickedUploadFile.fromPlatformFile(file));
    }
    if (!context.mounted) return;

    cubit.addExtraFiles(converted, fileTooLargeMessage: l10n.fileTooLarge);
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
      isArabic: context.isRtl,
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
    final hasAiApiUrl = AppConstants.aiApiBaseUrl.trim().isNotEmpty;
    final hasTopNav = MainShellScope.hasTopNav(context);
    final isWide = context.screenWidth >= 680;

    return AppScaffold(
      showBack: showBack,
      showAppBar: !hasTopNav,
      backgroundColor: hasTopNav ? colors.surfaceVariant : null,
      maxWidth: isWide ? 820 : 640,
      child: BlocBuilder<ScanCubit, ScanState>(
        builder: (context, state) {
          final ccSlot = _ViewSlotSection(
            title: l10n.ccViewTitle,
            hint: l10n.ccViewHint,
            file: state.ccFile,
            enabled: !state.isSubmitting,
            onPick: () => _pickSingleView(context, isCc: true),
            onRemove: () => context.read<ScanCubit>().clearCcFile(),
          );
          final mloSlot = _ViewSlotSection(
            title: l10n.mloViewTitle,
            hint: l10n.mloViewHint,
            file: state.mloFile,
            enabled: !state.isSubmitting,
            onPick: () => _pickSingleView(context, isCc: false),
            onRemove: () => context.read<ScanCubit>().clearMloFile(),
          );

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
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: hasAiApiUrl ? colors.badgeNormal : colors.badgeNeedAction,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (hasAiApiUrl ? colors.badgeNormalText : colors.error)
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasAiApiUrl
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      size: 18,
                      color:
                          hasAiApiUrl ? colors.badgeNormalText : colors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasAiApiUrl
                            ? l10n.liveAiBanner
                            : l10n.aiApiNotConfigured,
                        style: styles.caption.copyWith(
                          color: hasAiApiUrl
                              ? colors.badgeNormalText
                              : colors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: ccSlot),
                    const SizedBox(width: 14),
                    Expanded(child: mloSlot),
                  ],
                )
              else ...[
                ccSlot,
                const SizedBox(height: 16),
                mloSlot,
              ],

              const SizedBox(height: 20),
              Text(
                l10n.additionalFilesTitle,
                style: styles.labelLarge.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              if (state.extraFiles.isNotEmpty) ...[
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.extraFiles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return PickedFileCard(
                      file: state.extraFiles[index],
                      enabled: !state.isSubmitting,
                      onRemove: () =>
                          context.read<ScanCubit>().removeExtraFileAt(index),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () => _pickExtraFiles(context),
                icon: const Icon(Icons.attach_file_rounded, size: 18),
                label: Text(l10n.addExtraFiles),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),

              if (state.errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.badgeNeedAction,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppErrorFormatter.format(
                      state.errorMessage!,
                      isArabic: context.isRtl,
                      fallback: l10n.errorSomethingWrong,
                    ),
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
              if (!state.canSubmit && !state.isSubmitting)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.bothViewsRequired,
                    style: styles.caption.copyWith(color: colors.textSecondary),
                  ),
                ),
              Text(
                l10n.disclaimer,
                style: styles.caption.copyWith(color: colors.textHint),
              ),
              const SizedBox(height: 20),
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

class _ViewSlotSection extends StatelessWidget {
  const _ViewSlotSection({
    required this.title,
    required this.hint,
    required this.file,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
  });

  final String title;
  final String hint;
  final PickedUploadFile? file;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: styles.labelLarge.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 8),
        if (file == null)
          DropZone(
            label: title,
            hint: hint,
            onTap: enabled ? onPick : () {},
          )
        else
          PickedFileCard(
            file: file!,
            enabled: enabled,
            onRemove: onRemove,
          ),
      ],
    );
  }
}
