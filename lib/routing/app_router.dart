import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_scope.dart';
import '../features/auth/auth_controller.dart';
import '../ui/admin_coming_soon_page.dart';
import '../ui/landing_page.dart';
import '../ui/login_page.dart';
import '../ui/register_page.dart';
import '../ui/user_dashboard_page.dart';

GoRouter createAppRouter(AuthController auth) {
  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;
      final loggedIn = auth.isAuthenticated;
      final admin = auth.isAdmin;
      final isAuthRoute = path == '/login' || path == '/register';

      if (!loggedIn && (path == '/dashboard' || path == '/admin')) {
        return '/login';
      }
      if (loggedIn && admin && path == '/dashboard') {
        return '/admin';
      }
      if (loggedIn && !admin && path == '/admin') {
        return '/dashboard';
      }
      if (loggedIn && isAuthRoute) {
        return admin ? '/admin' : '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => UserDashboardPage(auth: AppRoot.authOf(context)),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => AdminComingSoonPage(auth: AppRoot.authOf(context)),
      ),
    ],
  );
}
