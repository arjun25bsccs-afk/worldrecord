import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Canonical dot/pill page indicator for onboarding and carousel flows.
///
/// The active page is an elongated pill; inactive pages are small dots. Pass
/// [onPageSelected] to let users tap a dot to jump to that page.
class AppPageIndicator extends StatelessWidget {
  const AppPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onPageSelected,
    this.activeColor,
    this.inactiveColor,
  })  : assert(count > 0),
        assert(currentIndex >= 0 && currentIndex < count);

  final int count;
  final int currentIndex;
  final ValueChanged<int>? onPageSelected;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final Color active = activeColor ?? AppColors.tealDark;
    final Color inactive = inactiveColor ?? AppColors.borderStrong;

    return Semantics(
      label: 'Page ${currentIndex + 1} of $count',
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < count; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            Semantics(
              button: onPageSelected != null,
              label: 'Go to page ${i + 1}',
              child: GestureDetector(
                onTap: onPageSelected == null ? null : () => onPageSelected!(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: i == currentIndex ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == currentIndex ? active : inactive,
                      borderRadius: AppRadii.radiusPill,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
