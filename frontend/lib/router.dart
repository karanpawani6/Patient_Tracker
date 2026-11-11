import 'package:go_router/go_router.dart';

import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'state/auth_provider.dart';

/// Builds the app's navigation.
///
/// The important part is `redirect`: it runs before every navigation and
/// whenever AuthProvider changes (`refreshListenable`). It is the single
/// guard that decides which screens a user may see:
/// - still loading      -> splash
/// - signed out         -> only /login and /register
/// - signed in          -> everything except /login and /register
GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthPage = location == '/login' || location == '/register';

      switch (auth.status) {
        case AuthStatus.loading:
          return location == '/splash' ? null : '/splash';
        case AuthStatus.signedOut:
          return onAuthPage ? null : '/login';
        case AuthStatus.signedIn:
          return (onAuthPage || location == '/splash') ? '/' : null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/', builder: (_, _) => const HomeShell()),
    ],
  );
}
