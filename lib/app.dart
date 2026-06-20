import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/role_based_nav_widget.dart';

/// The root MaterialApp widget for NearHelp.
/// Configures theme, routes, and the role-based navigation entry point.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NearHelp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const RoleBasedNavWidget(),
    );
  }
}
