import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/bookings/presentation/screens/booking_confirmation_screen.dart';
import '../../features/bookings/presentation/screens/booking_screen.dart';
import '../../features/destinations/presentation/screens/destination_detail_screen.dart';
import '../../features/destinations/presentation/screens/destination_list_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/packages/presentation/screens/package_detail_screen.dart';
import '../../features/packages/presentation/screens/package_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../shared/screens/main_shell_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// All named route paths in one place.
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String destinationList = '/destinations';
  static const String destinationDetail = '/destinations/:id';
  static const String packageList = '/destinations/:id/packages';
  static const String packageDetail = '/packages/:id';
  static const String booking = '/booking/:packageId';
  static const String bookingConfirmation = '/booking/confirmation/:bookingId';
  static const String profile = '/profile';
}

/// Riverpod provider that vends the [GoRouter] instance.
/// The router watches [authStateProvider] to redirect unauthenticated users.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Not logged in and not on an auth screen → send to login.
      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;

      // Already logged in and on auth screen → send to home.
      if (isLoggedIn && isAuthRoute) return AppRoutes.home;

      return null; // No redirect needed.
    },
    routes: [
      // ── Auth Routes ──────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Shell (bottom nav) ───────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => MainShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.destinationList,
            name: 'destinationList',
            builder: (context, state) => const DestinationListScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Detail Routes (push over shell) ──────────────────────────────────
      GoRoute(
        path: AppRoutes.destinationDetail,
        name: 'destinationDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DestinationDetailScreen(destinationId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.packageList,
        name: 'packageList',
        builder: (context, state) {
          final destinationId = state.pathParameters['id']!;
          return PackageListScreen(destinationId: destinationId);
        },
      ),
      GoRoute(
        path: AppRoutes.packageDetail,
        name: 'packageDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PackageDetailScreen(packageId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.booking,
        name: 'booking',
        builder: (context, state) {
          final packageId = state.pathParameters['packageId']!;
          return BookingScreen(packageId: packageId);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        name: 'bookingConfirmation',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return BookingConfirmationScreen(bookingId: bookingId);
        },
      ),
    ],
  );
});
