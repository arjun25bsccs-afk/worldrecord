import 'package:material_ui/material_ui.dart';

import 'theme/theme.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// Screens, routes and navigation are implemented in later milestones.
class SalaryScopeApp extends StatelessWidget {
  const SalaryScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salary Scope',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Text('Salary Scope'),
        ),
      ),
    );
  }
}
