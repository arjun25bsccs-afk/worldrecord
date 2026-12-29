import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_card.dart';
import 'app_loading_indicator.dart';

/// Blocking loading overlay that wraps screen content.
///
/// When [isLoading] is true, absorbs taps so users cannot double-submit and
/// displays a centered [AppLoadingIndicator] with an optional [message].
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.child,
    this.isLoading = false,
    this.message,
  });

  final Widget child;
  final bool isLoading;
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return child;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color scrimColor =
        (isDark ? AppColors.navyDark : AppColors.white).withValues(alpha: 0.72);

    return Stack(
      children: <Widget>[
        child,
        Positioned.fill(
          child: Semantics(
            container: true,
            liveRegion: true,
            label: message ?? 'Loading',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: ColoredBox(
                color: scrimColor,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: AppCard(
                      variant: isDark
                          ? AppCardVariant.standard
                          : AppCardVariant.elevated,
                      child: AppLoadingIndicator(
                        label: message,
                        color: isDark ? AppColors.tealLight : AppColors.teal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
