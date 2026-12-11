import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/maintenance/maintenance_list_screen.dart';
import '../../features/maintenance/maintenance_detail_screen.dart';
import '../../features/store/store_requests_screen.dart';
import '../../features/petty_cash/petty_cash_screen.dart';
import '../../features/evacuations/evacuations_screen.dart';
import '../../features/cleaning/cleaning_screen.dart';
import '../../features/technicians/technician_performance_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';

GoRouter buildRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      final status = authProvider.status;

      if (status == AuthStatus.unknown) return null; // لسه بنتأكد من حالة الجلسة
      if (status == AuthStatus.unauthenticated) return loggingIn ? null : '/login';
      if (status == AuthStatus.authenticated && loggingIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(
        path: '/maintenance',
        builder: (context, state) => const MaintenanceListScreen(),
      ),
      GoRoute(
        path: '/maintenance/:id',
        builder: (context, state) => MaintenanceDetailScreen(
          id: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/store-requests', builder: (context, state) => const StoreRequestsScreen()),
      GoRoute(path: '/petty-cash', builder: (context, state) => const PettyCashScreen()),
      GoRoute(path: '/evacuations', builder: (context, state) => const EvacuationsScreen()),
      GoRoute(path: '/cleaning', builder: (context, state) => const CleaningScreen()),
      GoRoute(
        path: '/technician-performance',
        builder: (context, state) => const TechnicianPerformanceScreen(),
      ),
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('الصفحة غير موجودة: ${state.uri}')),
    ),
  );
}
