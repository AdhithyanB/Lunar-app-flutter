// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/catalogue/screens/catalogue_screen.dart';
import '../../features/catalogue/screens/product_detail_screen.dart';
import '../../features/orders/screens/order_form_screen.dart';
import '../../features/orders/screens/order_confirmation_screen.dart';
import '../../features/orders/screens/order_history_screen.dart';
import '../../features/orders/models/order_model.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

// ── Auth change notifier ──────────────────────────────────────────────────────
class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      debugPrint(
          'Auth state changed: ${user?.uid ?? "null"}');
      notifyListeners();
    });
  }
}

final _authListenable = _AuthStateListenable();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    refreshListenable: _authListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final user     = FirebaseAuth.instance.currentUser;
      final isAuthed = user != null;
      final loc      = state.matchedLocation;

      debugPrint(
          'Router redirect — isAuthed: $isAuthed, loc: $loc');

      if (loc == '/splash' || loc == '/login') return null;
      if (loc.startsWith('/register'))          return null;

      if (!isAuthed) return '/login';

      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, state) {
          final extra =
              state.extra as Map<String, dynamic>? ?? {};
          return RegisterScreen(
            uid:   extra['uid']   as String? ?? '',
            phone: extra['phone'] as String? ?? '',
          );
        },
      ),

      // ── Main shell with bottom nav ─────────────────────
      ShellRoute(
        builder: (context, state, child) =>
            MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/catalogue',
            builder: (_, __) => const CatalogueScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (_, __) =>
                const OrderHistoryScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Detail screens ─────────────────────────────────
      GoRoute(
        path: '/product/:id',
        builder: (_, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/order-form',
        builder: (_, __) => const OrderFormScreen(),
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (_, state) {
          final extra = state.extra;

          // New format — map with full order details
          if (extra is Map<String, dynamic>) {
            final rawItems =
                extra['items'] as List? ?? [];
            final items = rawItems
                .whereType<OrderItem>()
                .toList();
            return OrderConfirmationScreen(
              orderId: extra['orderId']
                      as String? ??
                  '',
              userName: extra['userName']
                      as String? ??
                  '',
              userPhone: extra['userPhone']
                      as String? ??
                  '',
              deliveryAddress:
                  extra['deliveryAddress']
                          as String? ??
                      '',
              items:       items,
              totalAmount: extra['totalAmount']
                      as double? ??
                  0,
            );
          }

          // Fallback — just order ID string
          return OrderConfirmationScreen(
            orderId: extra as String? ?? '',
          );
        },
      ),
    ],
  );
});
