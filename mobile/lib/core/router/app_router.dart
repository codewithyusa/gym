import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/setup/presentation/screens/setup_screen.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, __) => refresh.value++);
  ref.listen(seenOnboardingProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final seen = ref.read(seenOnboardingProvider);
      final loc = state.matchedLocation;
      final onAuthPage = loc == RouteNames.login || loc == RouteNames.register;
      final onOnboarding = loc == RouteNames.onboarding;

      return switch (status) {
        AuthStatus.unknown => loc == RouteNames.splash ? null : RouteNames.splash,
        AuthStatus.unauthenticated => !seen
            ? (onOnboarding ? null : RouteNames.onboarding)
            : (onAuthPage ? null : RouteNames.login),
        AuthStatus.authenticated =>
          (onAuthPage || onOnboarding || loc == RouteNames.splash)
              ? RouteNames.home
              : null,
      };
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: RouteNames.onboarding, builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: RouteNames.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: RouteNames.home,
        builder: (_, __) => const SetupGate(child: HomeScreen()),
      ),
    ],
  );
});