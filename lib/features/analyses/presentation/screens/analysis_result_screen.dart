import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_error_formatter.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/analysis_file_model.dart';
import '../../model/analysis_model.dart';
import '../../repository/analysis_repository.dart';
import '../widgets/result_tone_badge.dart';

class AnalysisResultScreen extends StatefulWidget {
  const AnalysisResultScreen({
    super.key,
    required this.analysisId,
    this.initialAnalysis,
    AnalysisRepository? repository,
  }) : _repository = repository;

  final String analysisId;
  final AnalysisModel? initialAnalysis;
  final AnalysisRepository? _repository;

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  late final AnalysisRepository _repository;
  AnalysisModel? _analysis;
  final Map<String, String> _signedUrls = {};
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = widget._repository ?? AnalysisRepository();
    _analysis = widget.initialAnalysis;
    if (_analysis == null) {
      _loadAnalysis();
    } else {
      _loadSignedUrls(_analysis!.files);
    }
  }

  Future<void> _loadAnalysis() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await _repository.getAnalysisById(widget.analysisId);
      if (!mounted) return;
      if (fetched == null) {
        setState(() {
          _isLoading = false;
          _error = context.l10n.noData;
        });
        return;
      }
      setState(() {
        _analysis = fetched;
        _isLoading = false;
      });
      await _loadSignedUrls(fetched.files);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = AppErrorFormatter.format(e, isArabic: context.isRtl);
      });
    }
  }

  Future<void> _loadSignedUrls(List<AnalysisFileModel> files) async {
    for (final file in files) {
      try {
        final url = await _repository.createSignedFileUrl(file.storagePath);
        if (!mounted) return;
        setState(() {
          _signedUrls[file.storagePath] = url;
        });
      } catch (_) {
        // Ignore signed URL failure in offline/mocked widget tests.
      }
    }
  }

  Future<void> _openFile(AnalysisFileModel file) async {
    var url = _signedUrls[file.storagePath];
    if (url == null) {
      try {
        url = await _repository.createSignedFileUrl(file.storagePath);
        if (mounted) {
          setState(() => _signedUrls[file.storagePath] = url!);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.errorSomethingWrong)),
        );
        return;
      }
    }

    if (file.isImage && mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                InteractiveViewer(
                  child: Image.network(
                    url!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(32),
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton.filled(
                    tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isArabic = context.isRtl;

    return AppScaffold(
      showBack: true,
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.reports);
        }
      },
      maxWidth: 740,
      child: _buildBody(colors, styles, l10n, isArabic),
    );
  }

  Widget _buildBody(
    AppColors colors,
    AppTextStyles styles,
    AppLocalizations l10n,
    bool isArabic,
  ) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 64),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _analysis == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 44, color: colors.error),
            const SizedBox(height: 12),
            Text(
              _error ?? l10n.noData,
              style: styles.bodyMedium.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _loadAnalysis,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final analysis = _analysis!;
    final details = analysis.details;
    final dateFormatted = DateFormat.yMMMd(isArabic ? 'ar' : 'en')
        .add_jm()
        .format(analysis.displayDate.toLocal());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.analysisResultTitle,
          style: styles.heading1.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          dateFormatted,
          style: styles.bodySmall.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 18),

        // Hero Result Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ResultToneBadge(tone: details.tone, isArabic: isArabic),
                  if (details.biradsCategory != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        details.biradsCategory!,
                        style: styles.badgeText.copyWith(color: colors.primary),
                      ),
                    ),
                  // if (analysis.aiModelVersion != null &&
                  //     analysis.aiModelVersion!.isNotEmpty)
                  //   Container(
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 10,
                  //       vertical: 5,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: colors.surfaceVariant,
                  //       borderRadius: BorderRadius.circular(20),
                  //     ),
                  //     child: Text(
                  //       analysis.aiModelVersion!,
                  //       style: styles.badgeText
                  //           .copyWith(color: colors.textSecondary),
                  //     ),
                  //   ),
                  // if (details.isMock)
                  //   Container(
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 8,
                  //       vertical: 4,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: colors.secondaryLight.withValues(alpha: 0.45),
                  //       borderRadius: BorderRadius.circular(20),
                  //     ),
                  //     child: Text(
                  //       'Demo AI',
                  //       style: styles.badgeText.copyWith(
                  //         color: colors.primaryDark,
                  //       ),
                  //     ),
                  //   ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                details.label(isArabic),
                style: styles.heading2.copyWith(color: colors.textPrimary),
              ),
              if (details.confidence != null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.confidenceScore,
                      style: styles.labelMedium
                          .copyWith(color: colors.textSecondary),
                    ),
                    Text(
                      details.confidenceText(isArabic) ?? '',
                      style: styles.labelLarge.copyWith(color: colors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: details.confidence,
                    minHeight: 8,
                    backgroundColor: colors.surfaceVariant,
                    color: ResultToneBadge.resolveStyle(colors, details.tone)
                        .fg,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Clinical Summary Card
        _SectionCard(
          title: l10n.clinicalSummary,
          icon: Icons.summarize_outlined,
          child: Text(
            details.summary(isArabic),
            style: styles.bodyMedium.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: 16),

        // Key Findings Card
        _SectionCard(
          title: l10n.keyFindings,
          icon: Icons.biotech_outlined,
          child: Column(
            children: details
                .findings(isArabic)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item,
                            style: styles.bodyMedium
                                .copyWith(color: colors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Recommendations Card
        _SectionCard(
          title: l10n.recommendedNextSteps,
          icon: Icons.medical_services_outlined,
          child: Column(
            children: details
                .recommendations(isArabic)
                .asMap()
                .entries
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${entry.key + 1}',
                            style: styles.labelSmall.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: styles.bodyMedium
                                .copyWith(color: colors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Attached Files Card
        if (analysis.files.isNotEmpty) ...[
          _SectionCard(
            title:
                '${l10n.attachedFiles} (${analysis.files.length})',
            icon: Icons.attach_file_rounded,
            child: Column(
              children: analysis.files.map((file) {
                final signedUrl = _signedUrls[file.storagePath];
                final ext = (file.fileExtension ?? '').toUpperCase();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: file.isImage && signedUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  signedUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.image_outlined,
                                    color: colors.primary,
                                  ),
                                ),
                              )
                            : Icon(
                                file.isPdf
                                    ? Icons.picture_as_pdf_rounded
                                    : file.isImage
                                        ? Icons.image_rounded
                                        : Icons.insert_drive_file_rounded,
                                color: colors.primary,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: styles.labelMedium
                                  .copyWith(color: colors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (ext.isNotEmpty) ext,
                                file.formattedSize,
                              ].join(' · '),
                              style: styles.caption
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openFile(file),
                        child: Text(l10n.openFile),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Disclaimer
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            details.apiDisclaimer != null && !isArabic
                ? details.apiDisclaimer!
                : l10n.disclaimer,
            style: styles.caption.copyWith(color: colors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: styles.heading4.copyWith(color: colors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
