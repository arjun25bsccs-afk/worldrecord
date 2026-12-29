import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('variants render and fire onPressed without duplicates',
        (WidgetTester tester) async {
      int primaryTaps = 0;
      int accentTaps = 0;
      int outlinedTaps = 0;
      int textTaps = 0;
      int elevatedTaps = 0;

      await tester.pumpWidget(_host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppButton(
              label: 'Primary',
              onPressed: () => primaryTaps++,
            ),
            AppButton.accent(
              label: 'Accent',
              icon: Icons.bolt_outlined,
              onPressed: () => accentTaps++,
            ),
            AppButton.outlined(
              label: 'Outlined',
              onPressed: () => outlinedTaps++,
            ),
            AppButton.text(
              label: 'Text',
              trailingIcon: Icons.arrow_forward,
              onPressed: () => textTaps++,
            ),
            AppButton(
              label: 'Elevated',
              variant: AppButtonVariant.elevated,
              onPressed: () => elevatedTaps++,
            ),
          ],
        ),
      ));

      expect(
          tester.widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Primary')),
          isNotNull);
      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Accent'));
      await tester.tap(find.text('Outlined'));
      await tester.tap(find.text('Text'));
      await tester.tap(find.text('Elevated'));

      expect(primaryTaps, 1);
      expect(accentTaps, 1);
      expect(outlinedTaps, 1);
      expect(textTaps, 1);
      expect(elevatedTaps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading state disables tap and shows shared spinner',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_host(
        AppButton(
          label: 'Submit salary',
          loadingLabel: 'Submitting...',
          isLoading: true,
          onPressed: () => taps++,
        ),
      ));

      expect(find.byType(AppLoadingIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Submitting...'), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(taps, 0);
    });

    testWidgets('disabled button and onDark/compact/expanded variants work',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        ColoredBox(
          color: AppColors.navy,
          child: Column(
            children: <Widget>[
              const AppButton(label: 'Disabled', onPressed: null),
              AppButton.primary(
                label: 'On dark',
                onDark: true,
                isCompact: true,
                isExpanded: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
    });

    testWidgets('works inside horizontal Row with unbounded child constraints',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        Row(
          children: <Widget>[
            AppButton.outlined(label: 'Cancel', onPressed: () {}),
            AppSpacing.hGapSm,
            AppButton.primary(label: 'Continue', onPressed: () {}),
          ],
        ),
      ));
      expect(tester.takeException(), isNull);
    });
  });

  group('AppIconButton', () {
    testWidgets('renders tooltip and handles taps',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_host(
        AppIconButton(
          icon: Icons.tune,
          tooltip: 'Filter salaries',
          filled: true,
          onPressed: () => taps++,
        ),
      ));

      final IconButton iconButton = tester.widget<IconButton>(
        find.byType(IconButton),
      );
      expect(iconButton.tooltip, 'Filter salaries');
      await tester.tap(find.byType(AppIconButton));
      expect(taps, 1);
    });
  });

  group('AppTextField', () {
    testWidgets('edits text, validates via Form, and clears search text',
        (WidgetTester tester) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      final TextEditingController searchController =
          TextEditingController(text: 'Engineer');
      addTearDown(searchController.dispose);
      String? lastSearch;

      await tester.pumpWidget(_host(
        Form(
          key: formKey,
          child: Column(
            children: <Widget>[
              AppTextField(
                label: 'Job title',
                hint: 'e.g. Software Engineer',
                validator: (String? value) =>
                    (value == null || value.isEmpty) ? 'Required' : null,
              ),
              AppTextField.search(
                controller: searchController,
                onChanged: (String value) => lastSearch = value,
              ),
            ],
          ),
        ),
      ));

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);

      await tester.enterText(
          find.byType(EditableText).first, 'Backend Engineer');
      expect(formKey.currentState!.validate(), isTrue);

      expect(find.byTooltip('Clear'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      expect(searchController.text, isEmpty);
      expect(lastSearch, '');
      expect(find.byTooltip('Clear'), findsNothing);
    });

    testWidgets('currency factory renders symbol and numeric keyboard',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        const AppTextField.currency(
          label: 'Base salary',
          currencySymbol: '₹',
          hint: '12,00,000',
        ),
      ));

      final TextField field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType,
          const TextInputType.numberWithOptions(decimal: true));
      expect(find.text('₹'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('password obscuring toggles visibility',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        const AppTextField(label: 'PIN', obscureText: true),
      ));

      TextField inner() => tester.widget<TextField>(find.byType(TextField));
      expect(inner().obscureText, isTrue);

      await tester.tap(find.byTooltip('Show text'));
      await tester.pump();
      expect(inner().obscureText, isFalse);
    });
  });

  group('AppDropdownField', () {
    testWidgets('renders options and calls onChanged',
        (WidgetTester tester) async {
      String? selected;
      await tester.pumpWidget(_host(
        AppDropdownField<String>(
          label: 'Location',
          hint: 'Select city',
          options: const <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'blr', label: 'Bengaluru'),
            AppDropdownOption<String>(value: 'hyd', label: 'Hyderabad'),
          ],
          onChanged: (String? value) => selected = value,
        ),
      ));

      await tester.tap(find.byType(AppDropdownField<String>));
      await tester.pumpAndSettle();
      expect(find.text('Bengaluru'), findsWidgets);
      await tester.tap(find.text('Hyderabad').last);
      await tester.pumpAndSettle();
      expect(selected, 'hyd');
    });
  });

  group('AppCard', () {
    testWidgets('all variants render and handle taps',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(_host(
        Column(
          children: <Widget>[
            AppCard.hero(
              onTap: () => taps++,
              semanticLabel: 'Median salary card',
              child: Text(
                '₹24.5L median',
                style: AppTypography.amountMedium,
              ),
            ),
            AppCard.accent(
              child: const Text('Insight'),
            ),
            AppCard.elevated(
              child: const Text('Elevated'),
            ),
            AppCard.outlined(
              child: const Text('Outlined'),
            ),
          ],
        ),
      ));

      expect(find.text('₹24.5L median'), findsOneWidget);
      expect(find.text('Insight'), findsOneWidget);
      await tester.tap(find.text('₹24.5L median'));
      expect(taps, 1);

      // Non-interactive cards should not have InkWell wrappers.
      expect(
        find.ancestor(of: find.text('Insight'), matching: find.byType(InkWell)),
        findsNothing,
      );

      // Hero cards paint the navy gradient decoration.
      final BuildContext heroTextContext = tester.element(
        find.text('₹24.5L median'),
      );
      final TextStyle defaultHeroStyle =
          DefaultTextStyle.of(heroTextContext).style;
      expect(defaultHeroStyle.color, AppColors.white);

      final Ink heroInk = tester.widget<Ink>(
        find
            .ancestor(
              of: find.text('₹24.5L median'),
              matching: find.byType(Ink),
            )
            .first,
      );
      expect((heroInk.decoration as BoxDecoration).gradient, isNotNull);
    });

    testWidgets('renders cleanly in dark mode', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            children: const <Widget>[
              AppCard(
                child: Text('Dark standard'),
              ),
              AppCard.accent(
                child: Text('Dark accent'),
              ),
            ],
          ),
          theme: AppTheme.dark,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AppTopBar', () {
    testWidgets('works as Scaffold.appBar with title, subtitle and actions',
        (WidgetTester tester) async {
      int actionTaps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            appBar: AppTopBar(
              title: 'Benchmarks',
              subtitle: 'India · Tech roles',
              automaticallyImplyLeading: false,
              actions: <Widget>[
                AppIconButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Share',
                  onPressed: () => actionTaps++,
                ),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(40),
                child: Center(child: Text('Filters')),
              ),
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.text('Benchmarks'), findsOneWidget);
      expect(find.text('India · Tech roles'), findsOneWidget);
      await tester.tap(find.byTooltip('Share'));
      expect(actionTaps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('onDark style renders on navy background',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            appBar: AppTopBar(title: 'Negotiation', onDark: true),
            body: ColoredBox(color: AppColors.navy),
          ),
        ),
      );
      final AppBar bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, AppColors.navy);
    });
  });

  group('Navigation elements', () {
    const List<AppNavItem> items = <AppNavItem>[
      AppNavItem(
        label: 'Explore',
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
      ),
      AppNavItem(
        label: 'Insights',
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        badgeCount: 3,
      ),
      AppNavItem(
        label: 'Saved',
        icon: Icons.bookmark_outline,
        selectedIcon: Icons.bookmark,
      ),
    ];

    testWidgets('AppBottomNav selects destinations and shows badges',
        (WidgetTester tester) async {
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: const Center(child: Text('Body')),
            bottomNavigationBar: AppBottomNav(
              items: items,
              selectedIndex: 0,
              onSelected: (int i) => selected = i,
            ),
          ),
        ),
      );

      expect(find.byType(Badge), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      await tester.tap(find.text('Insights'));
      expect(selected, 1);
    });

    testWidgets(
        'AppNavigationRail renders from same items (compact & extended)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int? selected;
      for (final bool extended in <bool>[false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: Row(
                children: <Widget>[
                  AppNavigationRail(
                    items: items,
                    selectedIndex: 1,
                    extended: extended,
                    onSelected: (int i) => selected = i,
                  ),
                  const VerticalDivider(width: 1),
                  const Expanded(child: Center(child: Text('Content'))),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saved'));
        expect(selected, 2);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Loading indicators', () {
    testWidgets('AppLoadingIndicator sizes and labels render',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        Column(
          children: <Widget>[
            AppLoadingIndicator.small(),
            AppLoadingIndicator(),
            AppLoadingIndicator.large(label: 'Loading benchmarks...'),
          ],
        ),
      ));
      expect(find.byType(CircularProgressIndicator), findsNWidgets(3));
      expect(find.text('Loading benchmarks...'), findsOneWidget);

      final AppLoadingIndicator largeIndicator =
          tester.widget<AppLoadingIndicator>(
        find.widgetWithText(AppLoadingIndicator, 'Loading benchmarks...'),
      );
      expect(largeIndicator.size, 48);
    });

    testWidgets('AppLoadingOverlay blocks interaction only while loading',
        (WidgetTester tester) async {
      int taps = 0;
      Future<void> pumpOverlay(bool loading) {
        return tester.pumpWidget(_host(
          AppLoadingOverlay(
            isLoading: loading,
            message: 'Fetching salaries...',
            child: Center(
              child: AppButton(
                label: 'Load',
                onPressed: () => taps++,
              ),
            ),
          ),
        ));
      }

      await pumpOverlay(false);
      expect(find.text('Fetching salaries...'), findsNothing);
      await tester.tap(find.text('Load'));
      expect(taps, 1);

      await pumpOverlay(true);
      expect(find.text('Fetching salaries...'), findsOneWidget);
      await tester.tap(find.text('Load'), warnIfMissed: false);
      expect(taps, 1, reason: 'Overlay should absorb taps while loading');
    });

    testWidgets('AppSkeleton renders dimensions and disposes cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(
        const Column(
          children: <Widget>[
            AppSkeleton(width: 120),
            AppSkeleton.line(width: 200),
            AppSkeleton.card(height: 140),
          ],
        ),
      ));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  });
}
