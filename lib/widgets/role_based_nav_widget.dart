import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../views/customer/customer_home_screen.dart';
import '../views/provider/provider_home_screen.dart';
import '../views/admin/admin_dashboard_screen.dart';
import '../views/auth/login_screen.dart';
import 'loading_widget.dart';

/// Role-based navigation widget.
/// Routes users to the correct home screen based on their role.
class RoleBasedNavWidget extends StatelessWidget {
  const RoleBasedNavWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authVM, child) {
        // Show loading while initializing
        if (authVM.isLoading) {
          return const Scaffold(
            body: LoadingWidget(message: 'Loading...'),
          );
        }

        // Not logged in → login screen
        if (!authVM.isLoggedIn) {
          return const LoginScreen();
        }

        // Logged in → route by role
        switch (authVM.userRole) {
          case 'customer':
            return const CustomerHomeScreen();
          case 'provider':
            return const ProviderHomeScreen();
          case 'admin':
            return const AdminDashboardScreen();
          default:
            return const LoginScreen();
        }
      },
    );
  }
}
