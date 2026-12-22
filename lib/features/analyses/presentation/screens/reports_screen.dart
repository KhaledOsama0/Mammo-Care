import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_error_formatter.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/widgets/main_shell_scaffold.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../model/analysis_model.dart';
import '../../view_model/reports_cubit.dart';
import '../../view_model/reports_state.dart';
import '../widgets/result_tone_badge.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ReportsCubit>();
    if (cubit.state.loadStatus == ReportsLoadStatus.initial) {
      final isArabic = context.read<LocaleCubit>().isArabic;
      cubit.loadReports(isArabic: isArabic);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AnalysisModel analysis,
  ) async {
    final colors = AppColors.of(context);
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteReportTitle),
        content: Text(l10n.deleteReportConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final deleted = await context.read<ReportsCubit>().deleteReport(
            analysis,
            isArabic: context.isRtl,
          );
      if (deleted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportDeleted)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isArabic = context.isRtl;
    final hasTopNav = MainShellScope.hasTopNav(context);
    final isWide = context.screenWidth >= 600;

    return Scaffold(
      backgroundColor: isWide ? colors.surfaceVariant : colors.background,
      appBar: hasTopNav ? null : const HomeAppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: BlocBuilder<ReportsCubit, ReportsState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () => context
                    .read<ReportsCubit>()
                    .loadReports(isArabic: isArabic),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 32 : 20,
                    vertical: 20,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.yourHealthHistory,
                                style: styles.heading1
                                    .copyWith(color: colors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.securelyStored,
                                style: styles.bodyMedium
                                    .copyWith(color: colors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.retry,
                          onPressed: () => context
                              .read<ReportsCubit>()
                              .loadReports(isArabic: isArabic),
                          icon: Icon(
                            Icons.refresh_rounded,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // KPI Summary Strip
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryMetricCard(
                            label: l10n.totalReports,
                            value: '${state.totalCount}',
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryMetricCard(
                            label: l10n.thisYear,
                            value: '${state.thisYearCount}',
                            color: colors.success,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryMetricCard(
                            label: l10n.needAction,
                            value: '${state.needActionCount}',
                            color: colors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChipItem(
                            label: l10n.filterAll,
                            selected: state.filter == ReportsFilter.all,
                            onSelected: () => context
                                .read<ReportsCubit>()
                                .setFilter(ReportsFilter.all),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: l10n.filterCompleted,
                            selected: state.filter == ReportsFilter.completed,
                            onSelected: () => context
                                .read<ReportsCubit>()
                                .setFilter(ReportsFilter.completed),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: l10n.needAction,
                            selected:
                                state.filter == ReportsFilter.needsAttention,
                            onSelected: () => context
                                .read<ReportsCubit>()
                                .setFilter(ReportsFilter.needsAttention),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: l10n.filterRejected,
                            selected: state.filter == ReportsFilter.rejected,
                            onSelected: () => context
                                .read<ReportsCubit>()
                                .setFilter(ReportsFilter.rejected),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (state.loadStatus == ReportsLoadStatus.loading &&
                        state.analyses.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.loadStatus == ReportsLoadStatus.error &&
                        state.analyses.isEmpty)
                      _ErrorBox(
                        message: state.errorMessage != null
                            ? AppErrorFormatter.format(
                                state.errorMessage!,
                                isArabic: isArabic,
                                fallback: l10n.errorSomethingWrong,
                              )
                            : l10n.errorSomethingWrong,
                        onRetry: () => context
                            .read<ReportsCubit>()
                            .loadReports(isArabic: isArabic),
                      )
                    else if (state.filteredAnalyses.isEmpty)
                      _EmptyReportsCard(
                        onStartScan: () => context.go(AppRoutes.scan),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final items = state.filteredAnalyses;
                          if (constraints.maxWidth >= 680) {
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 212,
                              ),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return _ReportCard(
                                  analysis: item,
                                  isArabic: isArabic,
                                  isDeleting: state.deletingId == item.id,
                                  onTap: () => context.push(
                                    '${AppRoutes.reports}/${item.id}',
                                    extra: item,
                                  ),
                                  onDelete: () => _confirmDelete(context, item),
                                );
                              },
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _ReportCard(
                                analysis: item,
                                isArabic: isArabic,
                                isDeleting: state.deletingId == item.id,
                                onTap: () => context.push(
                                  '${AppRoutes.reports}/${item.id}',
                                  extra: item,
                                ),
                                onDelete: () => _confirmDelete(context, item),
                              );
                            },
                          );
                        },
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: styles.heading2.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: styles.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);

    return ChoiceChip(
      label: Text(
        label,
        style: styles.labelSmall.copyWith(
          color: selected ? colors.onPrimary : colors.textPrimary,
        ),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      side: BorderSide(color: selected ? colors.primary : colors.border),
      showCheckmark: false,
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.analysis,
    required this.isArabic,
    required this.isDeleting,
    required this.onTap,
    required this.onDelete,
  });

  final AnalysisModel analysis;
  final bool isArabic;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final details = analysis.details;
    final formattedDate = DateFormat.yMMMd(isArabic ? 'ar' : 'en')
        .format(analysis.displayDate.toLocal());
    final extensions = analysis.files
        .map((f) => (f.fileExtension ?? '').toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .take(3)
        .join(', ');

    return InkWell(
      onTap: isDeleting ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
          boxShadow: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ResultToneBadge(
                      tone: details.tone,
                      isArabic: isArabic,
                    ),
                  ),
                ),
                if (isDeleting)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    tooltip: l10n.delete,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: colors.textHint,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              details.label(isArabic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.heading4.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              details.summary(isArabic),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: styles.bodySmall.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.attach_file_rounded,
                  size: 14,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    extensions.isEmpty
                        ? l10n.filesCount(analysis.files.length)
                        : '${l10n.filesCount(analysis.files.length)} · $extensions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.caption.copyWith(color: colors.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: styles.caption.copyWith(color: colors.textHint),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyReportsCard extends StatelessWidget {
  const _EmptyReportsCard({required this.onStartScan});

  final VoidCallback onStartScan;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.description_outlined,
              size: 36,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noReportsYet,
            style: styles.heading3.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.noReportsSubtitle,
            textAlign: TextAlign.center,
            style: styles.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onStartScan,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: Text(l10n.startFirstScan),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 48),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 36, color: colors.error),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: styles.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
