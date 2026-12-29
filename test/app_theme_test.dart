import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Design tokens', () {
    test('brand palette is navy, teal and white', () {
      expect(AppColors.navy, const Color(0xFF0F2547));
      expect(AppColors.teal, const Color(0xFF0E9488));
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(
          AppColors.tealDark.computeLuminance() <
              AppColors.teal.computeLuminance(),
          isTrue);
    });

    test('spacing tokens follow a 4pt grid', () {
      for (final double value in <double>[
        AppSpacing.xxs,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xxxl,
        AppSpacing.huge,
        AppSpacing.section,
      ]) {
        expect(value % 4, 0, reason: '$value must be a multiple of 4');
      }
      expect(AppSpacing.buttonMinHeight, 48);
    });

    test('typography exposes tabular figures for salary amounts', () {
      expect(AppTypography.amountLarge.fontFeatures, isNotNull);
      expect(AppTypography.amountLarge.fontFeatures!.single.feature,
          FontFeature.tabularFigures().feature);
      expect(AppTypography.labelLarge.fontWeight, FontWeight.w600);
    });
  });

  group('AppTheme', () {
    test('light theme applies navy, teal and white tokens', () {
      final ThemeData theme = AppTheme.light;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppColors.navy);
      expect(theme.colorScheme.onPrimary, AppColors.white);
      expect(theme.colorScheme.secondary, AppColors.tealDark);
      expect(theme.colorScheme.surface, AppColors.white);
      expect(theme.cardTheme.color, AppColors.white);
      expect(theme.appBarTheme.backgroundColor, AppColors.white);
    });

    test('dark theme uses navy surfaces, teal accents and white text', () {
      final ThemeData theme = AppTheme.dark;
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.navyDark);
      expect(theme.colorScheme.primary, AppColors.tealLight);
      expect(theme.colorScheme.onSurface, AppColors.white);
      expect(theme.textTheme.bodyLarge?.color, AppColors.white);
    });

    test('button styles define primary, accent, outline and text variants', () {
      final ButtonStyle primary = AppButtonStyles.primary;
      final ButtonStyle accent = AppButtonStyles.accent;
      final ButtonStyle outlined = AppButtonStyles.outlined;
      final ButtonStyle text = AppButtonStyles.text;

      expect(primary.backgroundColor?.resolve(<WidgetState>{}), AppColors.navy);
      expect(
          primary.foregroundColor?.resolve(<WidgetState>{}), AppColors.white);
      expect(
          accent.backgroundColor?.resolve(<WidgetState>{}), AppColors.tealDark);
      expect(accent.foregroundColor?.resolve(<WidgetState>{}), AppColors.white);
      expect(
          outlined.foregroundColor?.resolve(<WidgetState>{}), AppColors.navy);
      expect(
          text.foregroundColor?.resolve(<WidgetState>{}), AppColors.tealDark);
      expect(primary.minimumSize?.resolve(<WidgetState>{})?.height,
          AppSpacing.buttonMinHeight);
    });

    test('card decorations and theme card shape match design tokens', () {
      final BoxDecoration card = AppDecorations.card;
      expect(card.color, AppColors.white);
      expect(card.borderRadius, BorderRadius.circular(AppRadii.lg));

      final BoxDecoration hero = AppDecorations.navyHeroCard;
      expect(hero.color, AppColors.navy);

      final RoundedRectangleBorder? shape =
          AppTheme.light.cardTheme.shape as RoundedRectangleBorder?;
      expect(shape, isNotNull);
      expect(shape!.borderRadius, BorderRadius.circular(AppRadii.lg));
    });
  });

  testWidgets('AppTheme light and dark build cards and buttons cleanly',
      (WidgetTester tester) async {
    for (final ThemeData theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Salary Scope')),
            body: Padding(
              padding: AppSpacing.screenPadding,
              child: Column(
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Text('Benchmark', style: AppTypography.titleLarge),
                    ),
                  ),
                  FilledButton(
                    onPressed: () {},
                    child: const Text('Compare salary'),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Filters'),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Learn more'),
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Base salary',
                      hintText: 'e.g. 120000',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Benchmark'), findsOneWidget);
      expect(
          find.widgetWithText(FilledButton, 'Compare salary'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
