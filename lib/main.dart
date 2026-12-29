import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SalaryScopeApp());
}

/// Root widget for Salary Scope.
///
/// M1 initializes the Flutter entry point only; screens, routes and navigation
/// are implemented in later milestones.
class SalaryScopeApp extends StatelessWidget {
  const SalaryScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salary Scope',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Salary Scope'),
        ),
      ),
    );
  }
}
