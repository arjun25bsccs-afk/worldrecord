import 'package:material_ui/material_ui.dart';

import '../models/negotiation_tip.dart';
import '../theme/theme.dart';
import 'app_card.dart';

/// Canonical card presenting a single [NegotiationTip] with its script.
///
/// Shared between the Home tips sheet and Benchmark tab so negotiation
/// guidance renders identically everywhere without duplicated card markup.
class NegotiationTipCard extends StatelessWidget {
  const NegotiationTipCard({
    super.key,
    required this.tip,
    this.margin = EdgeInsets.zero,
  });

  final NegotiationTip tip;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard(
      margin: margin,
      variant: tip.priority >= 5
          ? AppCardVariant.accent
          : AppCardVariant.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            tip.category.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: isDark ? AppColors.tealLight : AppColors.tealDark,
            ),
          ),
          AppSpacing.vGapXxs,
          Text(
            tip.title,
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXs,
          Text(
            tip.description,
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
            child: SelectableText(
              '"${tip.suggestedScript}"',
              style: AppTypography.bodyMedium.copyWith(
                color: titleColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
