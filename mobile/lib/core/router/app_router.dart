import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Text(title, style: Theme.of(context).textTheme.headlineLarge),
        ),
      );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const _Placeholder('SPLASH'),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const _Placeholder('LOGIN'),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const _Placeholder('REGISTER'),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (_, __) => const _Placeholder('HOME'),
      ),
    ],
  );
});