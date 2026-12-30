import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Canonical top app bar for Salary Scope screens.
///
/// Works directly as `Scaffold.appBar` because it implements
/// [PreferredSizeWidget]. Supports title + optional subtitle, leading/actions,
/// bottom widgets (such as [TabBar]) and a navy [onDark] style.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.centerTitle = false,
    this.bottom,
    this.onDark = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;
  final bool onDark;

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight +
            (subtitle != null ? 18.0 : 0.0) +
            (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color foreground =
        onDark ? AppColors.white : (isDark ? AppColors.white : AppColors.navy);
    final Color background =
        onDark ? AppColors.navy : (isDark ? AppColors.navy : AppColors.white);
    final Color subtle = onDark
        ? AppColors.textSecondaryOnDark
        : (isDark ? AppColors.textSecondaryOnDark : AppColors.navyMuted);

    final Widget titleWidget = subtitle == null
        ? Text(title)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                subtitle!,
                style: AppTypography.bodySmall.copyWith(color: subtle),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );

    return AppBar(
      title: titleWidget,
      toolbarHeight: subtitle != null ? kToolbarHeight + 18.0 : kToolbarHeight,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      actions: actions,
      backgroundColor: background,
      foregroundColor: foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor:
          onDark ? AppColors.navyDark.withValues(alpha: 0.3) : AppColors.border,
      iconTheme: IconThemeData(color: foreground, size: AppSpacing.iconMd),
      titleTextStyle: AppTypography.titleLarge.copyWith(color: foreground),
      shape: (bottom == null && !onDark && !isDark)
          ? const Border(
              bottom: BorderSide(color: AppColors.border),
            )
          : null,
      bottom: bottom,
    );
  }
}
