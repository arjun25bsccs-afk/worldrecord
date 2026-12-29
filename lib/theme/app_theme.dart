import 'package:material_ui/material_ui.dart';

import 'app_button_styles.dart';
import 'app_colors.dart';
import 'app_decorations.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Application [ThemeData] for Salary Scope (Material 3, light and dark).
///
/// Brand palette is consistently **navy blue, teal and white**:
/// - Light: white surfaces, navy primary/actions/text, teal accents.
/// - Dark: deep navy surfaces, teal primary accents, white text.
abstract final class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        colorScheme: AppColors.lightColorScheme,
        scaffoldColor: AppColors.surfaceSubtle,
        cardColor: AppColors.white,
        borderColor: AppColors.border,
        primaryTextColor: AppColors.navy,
        secondaryTextColor: AppColors.textSecondary,
        textTheme: AppTypography.lightTextTheme,
        filledButtonStyle: AppButtonStyles.primary,
        outlinedButtonStyle: AppButtonStyles.outlined,
        textButtonStyle: AppButtonStyles.text,
        fabBackground: AppColors.tealDark,
        fabForeground: AppColors.white,
        navIndicatorColor: AppColors.tealSoft,
        navSelectedColor: AppColors.tealDark,
        navUnselectedColor: AppColors.navyMuted,
        inputFillColor: AppColors.white,
        snackBarColor: AppColors.navy,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        colorScheme: AppColors.darkColorScheme,
        scaffoldColor: AppColors.navyDark,
        cardColor: AppColors.darkSurface,
        borderColor: AppColors.darkBorder,
        primaryTextColor: AppColors.white,
        secondaryTextColor: AppColors.textSecondaryOnDark,
        textTheme: AppTypography.darkTextTheme,
        filledButtonStyle: AppButtonStyles.primaryOnDark,
        outlinedButtonStyle: AppButtonStyles.outlinedOnDark,
        textButtonStyle: AppButtonStyles.textOnDark,
        fabBackground: AppColors.tealLight,
        fabForeground: AppColors.navyDark,
        navIndicatorColor: AppColors.darkSurfaceElevated,
        navSelectedColor: AppColors.tealLight,
        navUnselectedColor: AppColors.textSecondaryOnDark,
        inputFillColor: AppColors.darkSurfaceElevated,
        snackBarColor: AppColors.darkSurfaceElevated,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldColor,
    required Color cardColor,
    required Color borderColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    required TextTheme textTheme,
    required ButtonStyle filledButtonStyle,
    required ButtonStyle outlinedButtonStyle,
    required ButtonStyle textButtonStyle,
    required Color fabBackground,
    required Color fabForeground,
    required Color navIndicatorColor,
    required Color navSelectedColor,
    required Color navUnselectedColor,
    required Color inputFillColor,
    required Color snackBarColor,
  }) {
    final bool isLight = brightness == Brightness.light;
    final IconThemeData iconTheme = IconThemeData(
      color: primaryTextColor,
      size: AppSpacing.iconMd,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      canvasColor: scaffoldColor,
      cardColor: cardColor,
      dividerColor: borderColor,
      shadowColor: AppColors.navyDark.withValues(alpha: 0.15),
      focusColor: AppColors.teal.withValues(alpha: 0.14),
      hoverColor: AppColors.teal.withValues(alpha: 0.06),
      splashColor: AppColors.teal.withValues(alpha: 0.08),
      fontFamilyFallback: AppTypography.fontFamilyFallback,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: iconTheme,
      primaryIconTheme: iconTheme.copyWith(
        color: isLight ? AppColors.navy : AppColors.white,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: isLight ? AppColors.white : AppColors.navy,
        foregroundColor: primaryTextColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: borderColor,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: primaryTextColor,
        ),
        iconTheme: iconTheme,
        actionsIconTheme: iconTheme,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.navyDark.withValues(alpha: 0.08),
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radiusLg,
          side: BorderSide(color: borderColor),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledButtonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: AppButtonStyles.elevatedPrimary,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedButtonStyle),
      textButtonTheme: TextButtonThemeData(style: textButtonStyle),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: primaryTextColor,
          minimumSize: const Size(44, 44),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fabBackground,
        foregroundColor: fabForeground,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radiusLg,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: AppSpacing.inputPadding,
        labelStyle:
            AppTypography.bodyMedium.copyWith(color: secondaryTextColor),
        floatingLabelStyle: AppTypography.labelMedium.copyWith(
          color: isLight ? AppColors.tealDark : AppColors.tealLight,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(color: secondaryTextColor),
        helperStyle:
            AppTypography.bodySmall.copyWith(color: secondaryTextColor),
        errorStyle: AppTypography.bodySmall.copyWith(color: AppColors.error),
        prefixIconColor: secondaryTextColor,
        suffixIconColor: secondaryTextColor,
        border: AppDecorations.inputBorder,
        enabledBorder: AppDecorations.inputBorder,
        focusedBorder: AppDecorations.inputFocusedBorder,
        errorBorder: AppDecorations.inputErrorBorder,
        focusedErrorBorder: AppDecorations.inputFocusedErrorBorder,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: isLight ? AppColors.tealSoft : AppColors.darkSurfaceHigh,
        disabledColor: AppColors.surfaceMuted,
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radiusSm,
        ),
        labelStyle: AppTypography.labelMedium.copyWith(color: primaryTextColor),
        secondaryLabelStyle: AppTypography.labelMedium.copyWith(
          color: isLight ? AppColors.tealDark : AppColors.tealLight,
        ),
        padding: AppSpacing.chipPadding,
        checkmarkColor: isLight ? AppColors.tealDark : AppColors.tealLight,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight ? AppColors.white : AppColors.navy,
        surfaceTintColor: Colors.transparent,
        indicatorColor: navIndicatorColor,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelMedium.copyWith(color: navSelectedColor);
          }
          return AppTypography.labelMedium.copyWith(color: navUnselectedColor);
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
            (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
                color: navSelectedColor, size: AppSpacing.iconMd);
          }
          return IconThemeData(
              color: navUnselectedColor, size: AppSpacing.iconMd);
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isLight ? AppColors.white : AppColors.navy,
        selectedItemColor: navSelectedColor,
        unselectedItemColor: navUnselectedColor,
        selectedLabelStyle: AppTypography.labelMedium,
        unselectedLabelStyle: AppTypography.labelMedium,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: AppSpacing.listItemPadding,
        iconColor: isLight ? AppColors.tealDark : AppColors.tealLight,
        textColor: primaryTextColor,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: AppSpacing.borderWidth,
        space: AppSpacing.borderWidth,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.teal,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: snackBarColor,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.white,
        ),
        actionTextColor: AppColors.tealLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radiusMd,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isLight ? AppColors.white : AppColors.navy,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: primaryTextColor,
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: primaryTextColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radiusLg,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: isLight ? AppColors.navy : AppColors.white,
        unselectedLabelColor: secondaryTextColor,
        indicatorColor: AppColors.teal,
        labelStyle: AppTypography.labelLarge,
        unselectedLabelStyle: AppTypography.labelLarge,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.teal,
        selectionColor: AppColors.teal.withValues(alpha: 0.24),
        selectionHandleColor: AppColors.teal,
      ),
    );
  }
}
