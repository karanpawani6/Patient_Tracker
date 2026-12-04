import 'package:go_router/go_router.dart';

import 'screens/forgot_password_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/verify_email_screen.dart';
import 'state/auth_provider.dart';

/// Builds the app's navigation.
///
/// The important part is `redirect`: it runs before every navigation and
/// whenever AuthProvider changes (`refreshListenable`). It is the single
/// guard that decides which screens a user may see:
/// - still loading      -> splash
/// - signed out         -> only /login, /register, /forgot-password and
///                         /verify-email
/// - signed in          -> everything except those four
GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthPage =
          location == '/login' ||
          location == '/register' ||
          location == '/forgot-password' ||
          location == '/verify-email';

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
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) =>
            ForgotPasswordScreen(email: state.uri.queryParameters['email']),
      ),
      // The email is in the address; the password (to log in right after
      // verifying) is passed in memory as `extra`, never in the address.
      GoRoute(
        path: '/verify-email',
        builder: (_, state) => VerifyEmailScreen(
          email: state.uri.queryParameters['email'] ?? '',
          password: state.extra is String ? state.extra as String : null,
          sendCodeFirst: state.uri.queryParameters['resend'] == '1',
        ),
      ),
      GoRoute(path: '/', builder: (_, _) => const HomeShell()),
    ],
  );
}
