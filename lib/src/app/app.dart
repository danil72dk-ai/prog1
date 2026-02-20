import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/auth_gate.dart';
import '../features/auth/presentation/phone_auth_screen.dart';
import '../features/orders/presentation/create_order_screen.dart';
import '../features/orders/presentation/order_detail_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../widgets/root_scaffold.dart';

class ReverseAuctionApp extends ConsumerWidget {
  const ReverseAuctionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Service Reverse Auction',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      routerConfig: router,
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/auth',
    routes: [
      GoRoute(path: '/auth', builder: (_, __) => const PhoneAuthScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const AuthGate()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            RootScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, __) => const AuthGate(),
                routes: [
                  GoRoute(
                    path: 'create',
                    builder: (_, __) => const CreateOrderScreen(),
                  ),
                  GoRoute(
                    path: ':orderId',
                    builder: (context, state) =>
                        OrderDetailScreen(orderId: state.pathParameters['orderId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});
