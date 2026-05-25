import 'package:flutter/material.dart';

import '../screens/admin/admin_panel_screen.dart';
import '../screens/admin/users/user_management_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/donor/become_donor_screen.dart';
import '../screens/donor/donor_list_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/request/blood_request_list_screen.dart';
import '../screens/request/create_blood_request_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../services/auth_service.dart';
import 'theme.dart';

class RoktoShebaApp extends StatelessWidget {
  const RoktoShebaApp({super.key});

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final Map<String, WidgetBuilder> routes = {
      SplashScreen.routeName: (_) => const SplashScreen(),
      AuthWrapper.routeName: (_) => const AuthWrapper(),
      LoginScreen.routeName: (_) => const LoginScreen(),
      RegisterScreen.routeName: (_) => const RegisterScreen(),
      DashboardScreen.routeName: (_) => const DashboardScreen(),
      HomeScreen.routeName: (_) => const HomeScreen(),
      ProfileScreen.routeName: (_) => const ProfileScreen(),
      BecomeDonorScreen.routeName: (_) => const BecomeDonorScreen(),
      DonorListScreen.routeName: (_) => const DonorListScreen(),
      CreateBloodRequestScreen.routeName: (_) =>
          const CreateBloodRequestScreen(),
      BloodRequestListScreen.routeName: (_) => const BloodRequestListScreen(),
      AdminPanelScreen.routeName: (_) => const AdminPanelScreen(),
      UserManagementScreen.routeName: (_) => const UserManagementScreen(),
    };

    final builder = routes[settings.name] ?? routes[SplashScreen.routeName]!;

    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0.01),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rokto Sheba',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: SplashScreen.routeName,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  static const String routeName = '/auth-wrapper';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        if (snapshot.hasData) {
          return const DashboardScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
