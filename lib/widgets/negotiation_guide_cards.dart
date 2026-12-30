import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../utils/negotiation_playbook.dart';
import '../utils/salary_comparison.dart';
import 'app_card.dart';
import 'app_icon_button.dart';
import 'market_indicator_badge.dart';
import 'salary_range_bar.dart';

/// Reusable negotiation tip card for `NegotiationTipsScreen` (M16).
///
/// Presents category, priority, description, sample script and an optional
/// segment-specific note, plus an optional session-local bookmark button.
/// Complements the canonical NegotiationTipCard (kept unchanged for the Home
/// bottom sheet and Benchmark inline list).
class NegotiationGuideTipCard extends StatelessWidget {
  const NegotiationGuideTipCard({
    super.key,
    required this.tip,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.contextNote,
    this.margin = EdgeInsets.zero,
  });

  final NegotiationTip tip;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;

  /// Optional segment-specific coaching line (from `NegotiationPlaybook`).
  final String? contextNote;
  final EdgeInsetsGeometry margin;

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'research':
        return Icons.travel_explore_rounded;
      case 'compensation':
        return Icons.account_balance_wallet_outlined;
      case 'timing':
        return Icons.schedule_rounded;
      default:
        return Icons.tips_and_updates_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentColor = isDark ? AppColors.tealLight : AppColors.tealDark;

    final String applicability = tip.applicableRoles.isEmpty
        ? 'Applies to: all roles'
        : 'Applies to: ${tip.applicableRoles.join(', ')}';

    return AppCard(
      margin: margin,
      semanticLabel: 'Negotiation tip: ${tip.title}',
      variant:
          tip.priority >= 5 ? AppCardVariant.accent : AppCardVariant.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.tealSoft,
                  borderRadius: AppRadii.radiusPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      _iconForCategory(tip.category),
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        NegotiationPlaybook.categoryLabel(tip.category),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'Priority ${tip.priority}/5',
                    style: AppTypography.labelSmall.copyWith(color: bodyColor),
                  ),
                  if (onBookmarkToggle != null)
                    AppIconButton(
                      key: Key('neg-tip-bookmark-${tip.id}'),
                      icon: isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: isBookmarked
                          ? 'Remove tip from saved'
                          : 'Save tip for this session',
                      size: 20,
                      color: isBookmarked ? accentColor : bodyColor,
                      onPressed: onBookmarkToggle,
                    ),
                ],
              ),
            ],
          ),
          AppSpacing.vGapXs,
          Text(
            tip.title,
            key: Key('neg-tip-title-${tip.id}'),
            softWrap: true,
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Text(
            tip.description,
            softWrap: true,
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          Container(
            width: double.infinity,
            padding: AppSpacing.cardPaddingCompact,
            decoration: BoxDecoration(
              color: isDark ? AppColors.navyDark : AppColors.white,
              borderRadius: AppRadii.radiusMd,
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.format_quote_rounded,
                        size: 16, color: accentColor),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        'Sample script',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.vGapXxs,
                Text(
                  tip.suggestedScript,
                  key: Key('neg-tip-script-${tip.id}'),
                  softWrap: true,
                  style: AppTypography.bodyMedium.copyWith(
                    color: titleColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          if (contextNote != null && contextNote!.isNotEmpty) ...<Widget>[
            AppSpacing.vGapSm,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.insights_outlined, size: 16, color: accentColor),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    contextNote!,
                    softWrap: true,
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ),
              ],
            ),
          ],
          AppSpacing.vGapXs,
          Text(
            applicability,
            softWrap: true,
            style: AppTypography.labelSmall.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }
}

/// Reusable market range information card for negotiation preparation (M16).
///
/// Displays the segment's sample median, full min–max band, canonical
/// [SalaryRangeBar] with the user's salary marker, indicator badge, estimated
/// percentile and a practical anchor recommendation.
class NegotiationMarketRangeCard extends StatelessWidget {
  const NegotiationMarketRangeCard({
    super.key,
    required this.range,
    required this.salary,
    required this.segmentLabel,
    this.salaryLabel = 'Your marker',
    this.showFxNote = true,
    this.margin = EdgeInsets.zero,
  });

  /// Market range already expressed in the desired display currency.
  final SalaryRange range;

  /// Salary marker in the same currency as [range].
  final double salary;

  /// e.g. `Flutter Developer · Bengaluru · 3–5 years · Large (501–5,000)`.
  final String segmentLabel;
  final String salaryLabel;
  final bool showFxNote;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentColor = isDark ? AppColors.tealLight : AppColors.tealDark;

    final MarketSalaryIndicator indicator =
        NegotiationPlaybook.indicatorFor(salary, range);
    final String vsMedian = NegotiationPlaybook.vsMedianLabel(salary, range);
    final int percentile = MarketBenchmark.estimatePercentile(
      salary,
      range,
    ).round();
    final String medianFull = CurrencyFormatter.full(
      range.median,
      range.currency,
    );
    final String bandFull =
        '${CurrencyFormatter.full(range.min, range.currency)} – '
        '${CurrencyFormatter.full(range.max, range.currency)}';
    final String advice = NegotiationPlaybook.anchorAdvice(
      range: range,
      salary: salary,
    );

    return AppCard(
      margin: margin,
      semanticLabel: 'Market range information for $segmentLabel',
      variant: AppCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            segmentLabel,
            softWrap: true,
            style: AppTypography.labelMedium.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            medianFull,
            softWrap: true,
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Sample yearly median · ${range.sampleSize} sample profiles',
            softWrap: true,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapMd,
          SalaryRangeBar(range: range, markerValue: salary),
          AppSpacing.vGapXs,
          Text(
            'Full band: $bandFull per year',
            softWrap: true,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapMd,
          MarketIndicatorBadge(
            indicator: indicator,
            caption: vsMedian,
          ),
          AppSpacing.vGapXs,
          Text(
            'Estimated ${NegotiationPlaybook.ordinal(percentile)} percentile · '
            '$salaryLabel: ${CurrencyFormatter.full(salary, range.currency)}',
            softWrap: true,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapMd,
          Container(
            width: double.infinity,
            padding: AppSpacing.listItemPadding,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.surfaceSubtle,
              borderRadius: AppRadii.radiusMd,
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.lightbulb_outline_rounded,
                    size: 18, color: accentColor),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    advice,
                    softWrap: true,
                    style: AppTypography.bodySmall.copyWith(color: titleColor),
                  ),
                ),
              ],
            ),
          ),
          if (showFxNote) ...<Widget>[
            AppSpacing.vGapSm,
            Text(
              '${MarketBenchmark.fxSummary} · Illustrative bundled sample data.',
              softWrap: true,
              style: AppTypography.labelSmall.copyWith(color: bodyColor),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable preparation checklist card for `NegotiationTipsScreen` (M16).
///
/// Shows a numbered step badge, guidance detail, a rehearsal prompt box and an
/// optional session-local completion toggle.
class NegotiationPreparationCard extends StatelessWidget {
  const NegotiationPreparationCard({
    super.key,
    required this.item,
    required this.stepNumber,
    this.isDone = false,
    this.onToggleDone,
    this.margin = EdgeInsets.zero,
  });

  final NegotiationPreparationItem item;
  final int stepNumber;
  final bool isDone;
  final VoidCallback? onToggleDone;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentColor = isDark ? AppColors.tealLight : AppColors.tealDark;

    return AppCard(
      margin: margin,
      semanticLabel: 'Preparation step $stepNumber: ${item.title}',
      variant: isDone ? AppCardVariant.accent : AppCardVariant.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.tealDark : AppColors.navy,
                  shape: BoxShape.circle,
                ),
                child: isDone
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.white,
                      )
                    : Text(
                        '$stepNumber',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              AppSpacing.hGapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      softWrap: true,
                      style:
                          AppTypography.titleSmall.copyWith(color: titleColor),
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      item.detail,
                      softWrap: true,
                      style:
                          AppTypography.bodyMedium.copyWith(color: bodyColor),
                    ),
                  ],
                ),
              ),
              if (onToggleDone != null)
                AppIconButton(
                  key: Key('neg-prep-toggle-${item.id}'),
                  icon: isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  tooltip: isDone
                      ? 'Mark step ${item.title} incomplete'
                      : 'Mark step ${item.title} complete',
                  size: 24,
                  color: isDone ? accentColor : bodyColor,
                  onPressed: onToggleDone,
                ),
            ],
          ),
          AppSpacing.vGapSm,
          Container(
            width: double.infinity,
            padding: AppSpacing.listItemPadding,
            decoration: BoxDecoration(
              color: isDark ? AppColors.navyDark : AppColors.white,
              borderRadius: AppRadii.radiusMd,
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Rehearse this prompt',
                  style: AppTypography.labelSmall.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  item.prompt,
                  softWrap: true,
                  style: AppTypography.bodySmall.copyWith(
                    color: titleColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
