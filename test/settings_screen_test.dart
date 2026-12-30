import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salary_scope/screens/profile_screen.dart';
import 'package:salary_scope/screens/settings_screen.dart';
import 'package:salary_scope/theme/theme.dart';

Widget _wrap(Widget home,
    {ThemeData? theme, ThemeMode mode = ThemeMode.system}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    home: home,
  );
}

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _settleSnackbars(tester);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _textAt(WidgetTester tester, Key key) {
  final Finder textFinder =
      find.descendant(of: find.byKey(key), matching: find.byType(Text));
  return tester.widget<Text>(textFinder.first).data!;
}

void main() {
  group('SettingsScreen sections and defaults', () {
    testWidgets('renders theme, notification, privacy and account sections',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(const SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.byKey(const Key('settings-theme-card')), findsOneWidget);
      expect(
          find.byKey(const Key('settings-notifications-card')), findsOneWidget);
      expect(find.byKey(const Key('settings-privacy-card')), findsOneWidget);
      expect(find.byKey(const Key('settings-account-card')), findsOneWidget);

      expect(find.text('Theme preferences'), findsOneWidget);
      expect(find.text('Notification preferences'), findsOneWidget);
      expect(find.text('Privacy information'), findsOneWidget);
      expect(find.text('Account options'), findsOneWidget);

      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: System');
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-pay-alerts-switch')))
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-market-updates-switch')))
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-negotiation-reminders-switch')))
            .value,
        isFalse,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-weekly-digest-switch')))
            .value,
        isFalse,
      );

      // Privacy copy is explicit and offline-first.
      expect(find.textContaining('No uploads or tracking'), findsOneWidget);
      expect(
        find.textContaining('uploaded, synced, or sent to a server'),
        findsOneWidget,
      );
      expect(find.textContaining('Anonymous by design'), findsOneWidget);
    });

    testWidgets('theme selection updates summary and emits callback',
        (WidgetTester tester) async {
      final List<ThemeMode> modes = <ThemeMode>[];
      await tester.pumpWidget(
        _wrap(SettingsScreen(onThemeModeChanged: modes.add)),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('settings-theme-dark')));
      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: Dark');
      expect(modes, <ThemeMode>[ThemeMode.dark]);

      await _tapVisible(tester, find.byKey(const Key('settings-theme-light')));
      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: Light');
      expect(modes.last, ThemeMode.light);

      await _tapVisible(tester, find.byKey(const Key('settings-theme-system')));
      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: System');
      expect(modes.last, ThemeMode.system);
    });

    testWidgets('notification toggles, save, reset and account actions work',
        (WidgetTester tester) async {
      SettingsSessionSnapshot? saved;
      bool signedOut = false;
      bool openedProfile = false;
      final List<ThemeMode> modes = <ThemeMode>[];

      await tester.pumpWidget(
        _wrap(SettingsScreen(
          onSave: (SettingsSessionSnapshot s) => saved = s,
          onSignOut: () => signedOut = true,
          onOpenProfileDetail: () => openedProfile = true,
          onThemeModeChanged: modes.add,
        )),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('settings-theme-dark')));
      await _tapVisible(
          tester, find.byKey(const Key('settings-pay-alerts-switch')));
      await _tapVisible(
          tester, find.byKey(const Key('settings-market-updates-switch')));
      await _tapVisible(tester,
          find.byKey(const Key('settings-negotiation-reminders-switch')));
      await _tapVisible(
          tester, find.byKey(const Key('settings-weekly-digest-switch')));

      await _tapVisible(tester, find.byKey(const Key('settings-save-button')));
      expect(saved, isNotNull);
      expect(saved!.themeMode, ThemeMode.dark);
      expect(saved!.payAlerts, isFalse);
      expect(saved!.marketUpdates, isFalse);
      expect(saved!.negotiationReminders, isTrue);
      expect(saved!.weeklyDigest, isTrue);

      // Reset restores defaults.
      await _tapVisible(tester, find.byKey(const Key('settings-reset-button')));
      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: System');
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-pay-alerts-switch')))
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-market-updates-switch')))
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-negotiation-reminders-switch')))
            .value,
        isFalse,
      );
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-weekly-digest-switch')))
            .value,
        isFalse,
      );
      expect(modes.last, ThemeMode.system);

      await _tapVisible(
          tester, find.byKey(const Key('settings-open-profile-option')));
      expect(openedProfile, isTrue);

      await _tapVisible(
          tester, find.byKey(const Key('settings-sign-out-option')));
      expect(signedOut, isTrue);
    });

    testWidgets('embedded renders only body without outer AppTopBar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
          _wrap(const Scaffold(body: SettingsScreen(embedded: true))));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings-theme-card')), findsOneWidget);
      // No own AppTopBar title in embedded mode (Scaffold has no app bar).
      expect(find.byType(AppBar), findsNothing);
    });
  });

  group('SettingsScreen entry point', () {
    testWidgets('ProfileScreen opens Settings and receives saved theme/toggles',
        (WidgetTester tester) async {
      ThemeMode? changedMode;
      await tester.pumpWidget(_wrap(Scaffold(
        body:
            ProfileScreen(onThemeModeChanged: (ThemeMode m) => changedMode = m),
      )));
      await tester.pumpAndSettle();

      await _tapVisible(
          tester, find.byKey(const Key('profile-settings-button')));
      expect(find.byType(SettingsScreen), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('settings-theme-dark')));
      expect(changedMode, ThemeMode.dark);

      await _tapVisible(
          tester, find.byKey(const Key('settings-pay-alerts-switch')));
      await _tapVisible(tester, find.byKey(const Key('settings-save-button')));
      await _settleSnackbars(tester);

      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsNothing);
      // Profile screen reflects saved alerts state when reopened.
      await _tapVisible(
          tester, find.byKey(const Key('profile-settings-button')));
      expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('settings-pay-alerts-switch')))
            .value,
        isFalse,
      );
      expect(_textAt(tester, const Key('settings-theme-summary')),
          'Active theme: Dark');
    });

    testWidgets('onOpenSettings override is invoked',
        (WidgetTester tester) async {
      bool opened = false;
      await tester.pumpWidget(_wrap(Scaffold(
        body: ProfileScreen(onOpenSettings: () => opened = true),
      )));
      await tester.pumpAndSettle();

      await _tapVisible(
          tester, find.byKey(const Key('profile-settings-button')));
      expect(opened, isTrue);
      expect(find.byType(SettingsScreen), findsNothing);
    });
  });

  group('SettingsScreen overflow and theming sweeps', () {
    testWidgets('zero overflow across viewports in light and dark',
        (WidgetTester tester) async {
      for (final ThemeData theme in <ThemeData>[
        AppTheme.light,
        AppTheme.dark
      ]) {
        for (final Size size in <Size>[
          const Size(320, 568),
          const Size(360, 800),
          const Size(800, 360),
          const Size(768, 1024),
          const Size(1440, 900),
        ]) {
          _setViewSize(tester, size);
          await tester.pumpWidget(_wrap(const SettingsScreen(), theme: theme));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull,
              reason: '${theme.brightness} $size');
        }
      }
    });
  });
}
