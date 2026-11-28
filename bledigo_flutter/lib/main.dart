import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'core/auth/auth_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/otp_verification_screen.dart';
import 'features/citoyen/citoyen_dashboard.dart';

import 'features/citoyen/submit_reclamation_screen.dart';
import 'features/citoyen/my_reclamations_screen.dart';
import 'features/citoyen/public_feed_screen.dart';
import 'features/citoyen/services_screen.dart';
import 'features/citoyen/my_demands_screen.dart';

import 'features/agent/agent_dashboard_screen.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/admin/admin_services_screen.dart';
import 'features/shared/profile_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initializeAuth()),
      ],
      child: const BlediGoApp(),
    ),
  );
}

class BlediGoApp extends StatelessWidget {
  const BlediGoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BlediGo',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

// Basic GoRouter setup (we will expand this later)
final GoRouter _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/verify-otp',
      builder: (context, state) => OtpVerificationScreen(registerData: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/citoyen/dashboard',
      builder: (context, state) => const CitoyenDashboard(),
    ),
    GoRoute(
      path: '/citoyen/submit',
      builder: (context, state) => const SubmitReclamationScreen(),
    ),
    GoRoute(
      path: '/citoyen/history',
      builder: (context, state) => const MyReclamationsScreen(),
    ),
    GoRoute(
      path: '/citoyen/feed',
      builder: (context, state) => const PublicFeedScreen(),
    ),
    GoRoute(
      path: '/citoyen/services',
      builder: (context, state) => const ServicesScreen(),
    ),
    GoRoute(
      path: '/citoyen/demands',
      builder: (context, state) => const MyDemandsScreen(),
    ),
    GoRoute(
      path: '/agent/dashboard',
      builder: (context, state) => const AgentDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/services',
      builder: (context, state) => const AdminServicesScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final isLoggedIn = auth.isAuthenticated;
    final isGoingToLogin = state.uri.toString() == '/login';

    if (!isLoggedIn && !isGoingToLogin) return '/login';
    if (isLoggedIn && isGoingToLogin) {
      if (auth.role == 'Citoyen') return '/citoyen/dashboard';
      if (auth.role == 'Agent') return '/agent/dashboard';
      if (auth.role == 'Admin') return '/admin/dashboard';
    }
    return null;
  },
);
