import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secured_ledger_app/app/router_config.dart';
import 'package:secured_ledger_app/features/splash/splash_screen.dart';
import 'package:secured_ledger_app/features/transactions/presentation/screens/home_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: kDebugMode,
  initialLocation: AppPaths.splash,
  routes: [
    GoRoute(
      path: AppPaths.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppPaths.home,
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);