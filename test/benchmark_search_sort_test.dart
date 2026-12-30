import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/data/sample_data_repository.dart';
import 'package:salary_scope/models/models.dart';
import 'package:salary_scope/screens/benchmark_screen.dart';
import 'package:salary_scope/screens/main_navigation_screen.dart';
import 'package:salary_scope/theme/theme.dart';
import 'package:salary_scope/utils/currency_formatter.dart';
import 'package:salary_scope/utils/market_benchmark.dart';
import 'package:salary_scope/widgets/widgets.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: home,
  );
}

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _enterSearch(
  WidgetTester tester,
  Key fieldKey,
  String text,
) async {
  final Finder finder = find.byKey(fieldKey);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: finder, matching: find.byType(EditableText)),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final Finder finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _selectSort(
  WidgetTester tester,
  Key dropdownKey,
  String optionLabel,
) async {
  final Finder dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

Future<void> _selectFormDropdown(
  WidgetTester tester,
  Key dropdownKey,
  String optionLabel,
) async {
  final Finder dropdown = find.byKey(dropdownKey);
  await tester.ensureVisible(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(optionLabel).last);
  await tester.pumpAndSettle();
}

String _salaryText(WidgetTester tester) {
  return tester
      .widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('benchmark-salary-field')),
          matching: find.byType(TextField),
        ),
      )
      .controller!
      .text;
}

String _searchText(WidgetTester tester, Key fieldKey) {
  return tester
      .widget<TextField>(
        find.descendant(
            of: find.byKey(fieldKey), matching: find.byType(TextField)),
      )
      .controller!
      .text;
}

List<String> _visualOrder(
  WidgetTester tester,
  List<String> presentIds,
  String keyPrefix,
) {
  final List<MapEntry<String, double>> positions = <MapEntry<String, double>>[
    for (final String id in presentIds)
      MapEntry<String, double>(
        id,
        tester.getTopLeft(find.byKey(Key('$keyPrefix$id'))).dy,
      ),
  ];
  positions.sort((MapEntry<String, double> a, MapEntry<String, double> b) {
    return a.value.compareTo(b.value);
  });
  return <String>[for (final MapEntry<String, double> e in positions) e.key];
}

void _expectRoleItemsVisible(WidgetTester tester, List<String> visibleIds) {
  for (final JobRole role in SampleDataRepository.jobRoles) {
    final Finder finder = find.byKey(Key('benchmark-role-item-${role.id}'));
    if (visibleIds.contains(role.id)) {
      expect(finder, findsOneWidget,
          reason: 'expected visible role ${role.id}');
    } else {
      expect(finder, findsNothing, reason: 'expected hidden role ${role.id}');
    }
  }
}

void _expectBenchmarkItemsVisible(
  WidgetTester tester,
  List<String> visibleIds,
) {
  for (final SalaryBenchmarkItem item
      in SampleDataRepository.salaryBenchmarks) {
    final Finder finder = find.byKey(Key('benchmark-item-${item.id}'));
    if (visibleIds.contains(item.id)) {
      expect(
        finder,
        findsOneWidget,
        reason: 'expected visible benchmark ${item.id}',
      );
    } else {
      expect(
        finder,
        findsNothing,
        reason: 'expected hidden benchmark ${item.id}',
      );
    }
  }
}

const List<String> _allRoleIds = <String>[
  'role-flutter',
  'role-backend',
  'role-designer',
];

const List<String> _allBenchmarkIds = <String>[
  'role-flutter-loc-bengaluru',
  'role-flutter-loc-london',
  'role-flutter-loc-remote',
  'role-backend-loc-bengaluru',
  'role-backend-loc-london',
  'role-backend-loc-remote',
  'role-designer-loc-bengaluru',
  'role-designer-loc-london',
  'role-designer-loc-remote',
];

const List<String> _medianHighToLowIds = <String>[
  'role-backend-loc-remote',
  'role-flutter-loc-remote',
  'role-backend-loc-london',
  'role-designer-loc-remote',
  'role-flutter-loc-london',
  'role-designer-loc-london',
  'role-backend-loc-bengaluru',
  'role-flutter-loc-bengaluru',
  'role-designer-loc-bengaluru',
];

void main() {
  group('SampleDataRepository search and sort (M22)', () {
    test('exposes deterministic unmodifiable salary benchmark list', () {
      expect(SampleDataRepository.salaryBenchmarks, hasLength(9));
      expect(
        SampleDataRepository.salaryBenchmarks
            .map((SalaryBenchmarkItem e) => e.id),
        _allBenchmarkIds,
      );
      for (final SalaryBenchmarkItem item
          in SampleDataRepository.salaryBenchmarks) {
        expect(
          item.currency,
          MarketBenchmark.currencyForLocation(item.location),
        );
        expect(item.range.median, greaterThan(item.range.min));
        expect(item.range.max, greaterThan(item.range.median));
        expect(
            item.medianInUsd,
            closeTo(
              MarketBenchmark.convert(item.median, item.currency, 'USD'),
              0.0001,
            ));
      }
      expect(
        () => SampleDataRepository.salaryBenchmarks
            .add(SampleDataRepository.salaryBenchmarks.first),
        throwsUnsupportedError,
      );
    });

    test('queryJobRoles filters case-insensitively and across fields', () {
      expect(
        SampleDataRepository.queryJobRoles().map((JobRole r) => r.id).toList(),
        _allRoleIds,
      );
      expect(
        SampleDataRepository.queryJobRoles(query: '   ')
            .map((JobRole r) => r.id)
            .toList(),
        _allRoleIds,
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'FLUTTER')
            .map((JobRole r) => r.id),
        <String>['role-flutter'],
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'engineering')
            .map((JobRole r) => r.id),
        <String>['role-flutter', 'role-backend'],
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'senior')
            .map((JobRole r) => r.id),
        <String>['role-backend'],
      );
      // Description token ('user research' lives only in Designer description).
      expect(
        SampleDataRepository.queryJobRoles(query: 'research')
            .map((JobRole r) => r.id),
        <String>['role-designer'],
      );
      // Multi-token AND matching is order independent.
      expect(
        SampleDataRepository.queryJobRoles(query: 'backend senior')
            .map((JobRole r) => r.id),
        <String>['role-backend'],
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'senior backend')
            .map((JobRole r) => r.id),
        <String>['role-backend'],
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'senior flutter'),
        isEmpty,
      );
      expect(
        SampleDataRepository.queryJobRoles(query: 'no-such-role-xyz'),
        isEmpty,
      );

      final List<JobRole> result = SampleDataRepository.queryJobRoles();
      expect(() => result.clear(), throwsUnsupportedError);
      // Repository backing list is untouched.
      expect(
        SampleDataRepository.jobRoles.map((JobRole r) => r.id).toList(),
        _allRoleIds,
      );
    });

    test('queryJobRoles supports title and median-pay sorting with ties', () {
      List<String> idsFor(JobRoleSortOrder sort) =>
          SampleDataRepository.queryJobRoles(sort: sort)
              .map((JobRole r) => r.id)
              .toList();

      expect(idsFor(JobRoleSortOrder.defaultOrder), _allRoleIds);
      expect(idsFor(JobRoleSortOrder.titleAscending), <String>[
        'role-flutter',
        'role-designer',
        'role-backend',
      ]);
      expect(idsFor(JobRoleSortOrder.titleDescending), <String>[
        'role-backend',
        'role-designer',
        'role-flutter',
      ]);
      expect(idsFor(JobRoleSortOrder.medianPayAscending), <String>[
        'role-designer',
        'role-flutter',
        'role-backend',
      ]);
      expect(idsFor(JobRoleSortOrder.medianPayDescending), <String>[
        'role-backend',
        'role-flutter',
        'role-designer',
      ]);

      // Median sort respects the reference city currency/market.
      final List<JobRole> remotePay = SampleDataRepository.queryJobRoles(
        sort: JobRoleSortOrder.medianPayDescending,
        referenceLocation: sampleRemoteGlobal,
      );
      expect(remotePay.first.id, 'role-backend');
      expect(remotePay.last.id, 'role-designer');

      // Combined search + sort.
      final List<JobRole> combined = SampleDataRepository.queryJobRoles(
        query: 'engineering',
        sort: JobRoleSortOrder.medianPayAscending,
      );
      expect(
        combined.map((JobRole r) => r.id),
        <String>['role-flutter', 'role-backend'],
      );
    });

    test(
        'querySalaryBenchmarks filters and sorts mixed currencies on USD basis',
        () {
      expect(
        SampleDataRepository.querySalaryBenchmarks(
          sort: SalaryBenchmarkSortOrder.defaultOrder,
        ).map((SalaryBenchmarkItem e) => e.id),
        _allBenchmarkIds,
      );

      final List<SalaryBenchmarkItem> london =
          SampleDataRepository.querySalaryBenchmarks(query: 'london');
      expect(london, hasLength(3));
      expect(
        london.every((SalaryBenchmarkItem e) => e.location.id == 'loc-london'),
        isTrue,
      );

      expect(
        SampleDataRepository.querySalaryBenchmarks(query: 'gbp').map(
          (SalaryBenchmarkItem e) => e.id,
        ),
        <String>[
          'role-flutter-loc-london',
          'role-backend-loc-london',
          'role-designer-loc-london',
        ],
      );
      expect(
        SampleDataRepository.querySalaryBenchmarks(query: 'INR'),
        hasLength(3),
      );
      expect(
        SampleDataRepository.querySalaryBenchmarks(query: 'flutter london')
            .map((SalaryBenchmarkItem e) => e.id),
        <String>['role-flutter-loc-london'],
      );
      expect(
        SampleDataRepository.querySalaryBenchmarks(query: 'no-match-zzz'),
        isEmpty,
      );

      final List<String> highToLow = SampleDataRepository.querySalaryBenchmarks(
              sort: SalaryBenchmarkSortOrder.medianHighToLow)
          .map((SalaryBenchmarkItem e) => e.id)
          .toList();
      expect(highToLow, _medianHighToLowIds);

      final List<String> lowToHigh = SampleDataRepository.querySalaryBenchmarks(
              sort: SalaryBenchmarkSortOrder.medianLowToHigh)
          .map((SalaryBenchmarkItem e) => e.id)
          .toList();
      expect(lowToHigh, _medianHighToLowIds.reversed.toList());

      final List<SalaryBenchmarkItem> byCity =
          SampleDataRepository.querySalaryBenchmarks(
        sort: SalaryBenchmarkSortOrder.cityAscending,
      );
      final List<String> cities =
          byCity.map((SalaryBenchmarkItem e) => e.location.city).toList();
      final List<String> sortedCities = List<String>.of(cities)..sort();
      expect(cities, sortedCities);
      expect(byCity, hasLength(9));

      final List<SalaryBenchmarkItem> byRole =
          SampleDataRepository.querySalaryBenchmarks(
        sort: SalaryBenchmarkSortOrder.roleAscending,
      );
      final List<String> titles =
          byRole.map((SalaryBenchmarkItem e) => e.role.title).toList();
      final List<String> sortedTitles = List<String>.of(titles)..sort();
      expect(titles, sortedTitles);

      // Default repository list is never reordered by queries.
      expect(
        SampleDataRepository.salaryBenchmarks
            .map((SalaryBenchmarkItem e) => e.id)
            .toList(),
        _allBenchmarkIds,
      );
    });

    test(
        'querySalaryBenchmarks tie-breaks stably and leaves custom source intact',
        () {
      final SalaryBenchmarkItem a = SampleDataRepository.salaryBenchmarks
          .firstWhere(
              (SalaryBenchmarkItem e) => e.id == 'role-backend-loc-london');
      final SalaryBenchmarkItem b = SampleDataRepository.salaryBenchmarks
          .firstWhere(
              (SalaryBenchmarkItem e) => e.id == 'role-flutter-loc-london');

      // Custom source has B before A; both are London items so city sort ties.
      final List<SalaryBenchmarkItem> source = <SalaryBenchmarkItem>[b, a];
      final List<SalaryBenchmarkItem> result =
          SampleDataRepository.querySalaryBenchmarks(
        sort: SalaryBenchmarkSortOrder.cityAscending,
        source: source,
      );
      expect(result.map((SalaryBenchmarkItem e) => e.id), <String>[b.id, a.id]);
      expect(source.first.id, b.id, reason: 'custom source not mutated');
      expect(() => result.add(a), throwsUnsupportedError);
    });
  });

  group('BenchmarkScreen search and sorting UI (M22)', () {
    testWidgets(
        'renders job role and salary benchmark search/sort lists from local data',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      // Existing form structure & presets remain intact.
      expect(find.byType(Form), findsOneWidget);
      expect(find.text('Job role'), findsOneWidget);
      for (final SalaryEntry entry in sampleSalaryEntries) {
        expect(
          find.byKey(Key('benchmark-preset-${entry.id}')),
          findsOneWidget,
        );
      }
      expect(
        find.textContaining(
          CurrencyFormatter.full(
            sampleFlutterEntry.baseSalary,
            sampleFlutterEntry.currency,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          CurrencyFormatter.full(
            sampleBackendEntry.baseSalary,
            sampleBackendEntry.currency,
          ),
        ),
        findsOneWidget,
      );

      // M22 controls and lists.
      expect(find.byKey(const Key('benchmark-roles-card')), findsOneWidget);
      expect(
        find.byKey(const Key('benchmark-salary-list-card')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('benchmark-role-search')), findsOneWidget);
      expect(find.byKey(const Key('benchmark-salary-search')), findsOneWidget);
      expect(
        find.byKey(const Key('benchmark-role-sort-dropdown')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('benchmark-salary-sort-dropdown')),
        findsOneWidget,
      );
      expect(find.text('3 of 3 roles · Bengaluru medians'), findsOneWidget);
      expect(
        find.text('9 of 9 benchmarks · Local sample bands'),
        findsOneWidget,
      );
      _expectRoleItemsVisible(tester, _allRoleIds);
      _expectBenchmarkItemsVisible(tester, _allBenchmarkIds);
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        _allRoleIds,
      );
      expect(
        _visualOrder(tester, _allBenchmarkIds, 'benchmark-item-'),
        _allBenchmarkIds,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'job role search updates list dynamically with empty & clear states',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      await _enterSearch(
        tester,
        const Key('benchmark-role-search'),
        'product',
      );
      _expectRoleItemsVisible(tester, const <String>['role-designer']);
      expect(find.text('1 of 3 roles · Bengaluru medians'), findsOneWidget);

      await _enterSearch(
        tester,
        const Key('benchmark-role-search'),
        'ENGINEERING',
      );
      _expectRoleItemsVisible(
        tester,
        const <String>['role-flutter', 'role-backend'],
      );

      await _enterSearch(
        tester,
        const Key('benchmark-role-search'),
        'zzzz-nothing',
      );
      _expectRoleItemsVisible(tester, const <String>[]);
      expect(
        find.byKey(const Key('benchmark-roles-empty')),
        findsOneWidget,
      );
      expect(
        find.text('No job roles match your search.'),
        findsOneWidget,
      );

      // Empty-state action restores full list.
      final Finder clearRolesAction = find.widgetWithText(
        AppButton,
        'Clear role filters',
      );
      await tester.ensureVisible(clearRolesAction);
      await tester.pumpAndSettle();
      await tester.tap(clearRolesAction);
      await tester.pumpAndSettle();
      _expectRoleItemsVisible(tester, _allRoleIds);
      expect(_searchText(tester, const Key('benchmark-role-search')), '');

      // Built-in AppTextField.search clear button also clears query.
      await _enterSearch(
        tester,
        const Key('benchmark-role-search'),
        'flutter',
      );
      _expectRoleItemsVisible(tester, const <String>['role-flutter']);
      final Finder clearIcon = find.descendant(
        of: find.byKey(const Key('benchmark-role-search')),
        matching: find.byIcon(Icons.close),
      );
      expect(clearIcon, findsOneWidget);
      await tester.ensureVisible(clearIcon);
      await tester.tap(clearIcon);
      await tester.pumpAndSettle();
      _expectRoleItemsVisible(tester, _allRoleIds);
      expect(_searchText(tester, const Key('benchmark-role-search')), '');
      expect(tester.takeException(), isNull);
    });

    testWidgets('job role sort dropdown reorders role cards dynamically',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      const Key sortKey = Key('benchmark-role-sort-dropdown');

      await _selectSort(tester, sortKey, 'Role A–Z');
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        const <String>['role-flutter', 'role-designer', 'role-backend'],
      );

      await _selectSort(tester, sortKey, 'Role Z–A');
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        const <String>['role-backend', 'role-designer', 'role-flutter'],
      );

      await _selectSort(tester, sortKey, 'Lowest median pay');
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        const <String>['role-designer', 'role-flutter', 'role-backend'],
      );

      await _selectSort(tester, sortKey, 'Highest median pay');
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        const <String>['role-backend', 'role-flutter', 'role-designer'],
      );

      await _tapKey(tester, const Key('benchmark-role-filter-reset'));
      expect(
        _visualOrder(tester, _allRoleIds, 'benchmark-role-item-'),
        _allRoleIds,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'tapping a role card updates form role, median and selected city context',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      await _tapKey(
        tester,
        const Key('benchmark-role-item-role-designer'),
      );

      // Form dropdown and hero median update dynamically.
      expect(
        find.byKey(
            const ValueKey<String>('benchmark-role-field-role-designer')),
        findsOneWidget,
      );
      final double designerMedian = MarketBenchmark.rangeFor(
        role: sampleDesignerRole,
        location: sampleBengaluru,
      ).median;
      expect(
        tester
            .widget<Text>(find.byKey(const Key('benchmark-median-amount')))
            .data,
        CurrencyFormatter.full(designerMedian, 'INR'),
      );
      expect(
        tester
            .widget<AppCard>(
              find.descendant(
                of: find.byKey(const Key('benchmark-role-item-role-designer')),
                matching: find.byType(AppCard),
              ).first,
            )
            .variant,
        AppCardVariant.accent,
      );

      // Changing city in the form updates role card median context too.
      await _selectFormDropdown(
        tester,
        const Key('benchmark-location-dropdown'),
        sampleLondon.city,
      );
      final SalaryRange londonDesigner = MarketBenchmark.rangeFor(
        role: sampleDesignerRole,
        location: sampleLondon,
      );
      expect(
        find.text(
          'Median in London: ${CurrencyFormatter.full(londonDesigner.median, londonDesigner.currency)}',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('salary benchmark search and sort compose dynamically',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      await _enterSearch(
        tester,
        const Key('benchmark-salary-search'),
        'London',
      );
      const List<String> londonIds = <String>[
        'role-flutter-loc-london',
        'role-backend-loc-london',
        'role-designer-loc-london',
      ];
      _expectBenchmarkItemsVisible(tester, londonIds);
      expect(
          find.text('3 of 9 benchmarks · Local sample bands'), findsOneWidget);

      await _enterSearch(
        tester,
        const Key('benchmark-salary-search'),
        'flutter london',
      );
      _expectBenchmarkItemsVisible(
        tester,
        const <String>['role-flutter-loc-london'],
      );

      await _enterSearch(
        tester,
        const Key('benchmark-salary-search'),
        'gbp-no-such-currency',
      );
      _expectBenchmarkItemsVisible(tester, const <String>[]);
      expect(
        find.byKey(const Key('benchmark-salary-empty')),
        findsOneWidget,
      );

      await _tapKey(tester, const Key('benchmark-salary-filter-reset'));
      _expectBenchmarkItemsVisible(tester, _allBenchmarkIds);
      expect(_searchText(tester, const Key('benchmark-salary-search')), '');

      const Key sortKey = Key('benchmark-salary-sort-dropdown');
      await _selectSort(tester, sortKey, 'Median: high to low');
      expect(
        _visualOrder(tester, _allBenchmarkIds, 'benchmark-item-'),
        _medianHighToLowIds,
      );

      await _selectSort(tester, sortKey, 'Median: low to high');
      expect(
        _visualOrder(tester, _allBenchmarkIds, 'benchmark-item-'),
        _medianHighToLowIds.reversed.toList(),
      );

      await _selectSort(tester, sortKey, 'Benchmark city (A–Z)');
      final List<String> byCityVisual = _visualOrder(
        tester,
        _allBenchmarkIds,
        'benchmark-item-',
      );
      final List<String> citiesInOrder = <String>[
        for (final String id in byCityVisual)
          SampleDataRepository.salaryBenchmarks
              .firstWhere((SalaryBenchmarkItem e) => e.id == id)
              .location
              .city,
      ];
      final List<String> expectedCities = List<String>.of(citiesInOrder)
        ..sort();
      expect(citiesInOrder, expectedCities);

      await _selectSort(tester, sortKey, 'Benchmark role (A–Z)');
      await _selectSort(tester, sortKey, 'Median: high to low');
      // Combine search with active sort: Remote benchmarks in pay-desc order.
      await _enterSearch(
        tester,
        const Key('benchmark-salary-search'),
        'remote',
      );
      const List<String> remoteHighToLow = <String>[
        'role-backend-loc-remote',
        'role-flutter-loc-remote',
        'role-designer-loc-remote',
      ];
      _expectBenchmarkItemsVisible(tester, remoteHighToLow);
      expect(
        _visualOrder(tester, remoteHighToLow, 'benchmark-item-'),
        remoteHighToLow,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a benchmark item fills form segment and median pay',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _wrap(const Scaffold(body: BenchmarkScreen())),
      );
      await tester.pumpAndSettle();

      final SalaryBenchmarkItem londonBackend =
          SampleDataRepository.salaryBenchmarks.firstWhere(
        (SalaryBenchmarkItem e) => e.id == 'role-backend-loc-london',
      );

      await _tapKey(
        tester,
        const Key('benchmark-item-role-backend-loc-london'),
      );

      expect(
        _salaryText(tester),
        londonBackend.range.median.round().toString(),
      );
      expect(
        find.byKey(
          const ValueKey<String>('benchmark-role-field-role-backend'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>('benchmark-city-field-loc-london'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('benchmark-median-amount')))
            .data,
        CurrencyFormatter.full(londonBackend.range.median, 'GBP'),
      );
      expect(find.text('Benchmark loaded: Senior Backend Engineer in London.'),
          findsOneWidget);

      // Benchmark item can run validation cleanly.
      await _tapKey(tester, const Key('benchmark-submit-button'));
      expect(find.text('Please enter your current salary.'), findsNothing);
      expect(find.textContaining('Last run:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search and sort state survives switching tabs in shell',
        (WidgetTester tester) async {
      _setViewSize(tester, const Size(390, 844));
      await tester.pumpWidget(_wrap(const MainNavigationScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Benchmark').first);
      await tester.pumpAndSettle();

      await _enterSearch(
        tester,
        const Key('benchmark-role-search'),
        'designer',
      );
      await _selectSort(
        tester,
        const Key('benchmark-role-sort-dropdown'),
        'Role Z–A',
      );
      await _enterSearch(
        tester,
        const Key('benchmark-salary-search'),
        'london',
      );

      await tester.tap(find.text('Compare').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Benchmark').first);
      await tester.pumpAndSettle();

      expect(
        _searchText(tester, const Key('benchmark-role-search')),
        'designer',
      );
      expect(
        _searchText(tester, const Key('benchmark-salary-search')),
        'london',
      );
      _expectRoleItemsVisible(tester, const <String>['role-designer']);
      _expectBenchmarkItemsVisible(tester, const <String>[
        'role-flutter-loc-london',
        'role-backend-loc-london',
        'role-designer-loc-london',
      ]);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'search and sort render cleanly across sizes and light/dark themes',
        (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(320, 568),
        Size(390, 844),
        Size(1280, 900),
      ];
      for (final Size size in sizes) {
        for (final ThemeData theme in <ThemeData>[
          AppTheme.light,
          AppTheme.dark
        ]) {
          _setViewSize(tester, size);
          await tester.pumpWidget(
            _wrap(
              const Scaffold(body: BenchmarkScreen()),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'initial layout at $size ${theme.brightness}',
          );

          await _enterSearch(
            tester,
            const Key('benchmark-role-search'),
            'flutter',
          );
          _expectRoleItemsVisible(tester, const <String>['role-flutter']);
          await _tapKey(
            tester,
            const Key('benchmark-role-item-role-flutter'),
          );

          await _selectSort(
            tester,
            const Key('benchmark-salary-sort-dropdown'),
            'Median: low to high',
          );
          expect(
            _visualOrder(tester, _allBenchmarkIds, 'benchmark-item-'),
            _medianHighToLowIds.reversed.toList(),
          );

          await _tapKey(
            tester,
            const Key('benchmark-item-role-flutter-loc-london'),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
