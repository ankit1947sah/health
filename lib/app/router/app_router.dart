import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/roles.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/patient/presentation/pages/patient_dashboard_page.dart';
import '../../features/appointments/presentation/pages/appointment_booking_page.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final user = authState.hasValue ? authState.value : null;
      final loggingIn = state.matchedLocation == '/login';

      if (user == null) {
        return loggingIn ? null : '/login';
      }

      if (loggingIn) {
        if (user.role == AppRole.patient) {
          return '/patient/dashboard';
        }
        // For this slice we only route patient role; others can be added later.
        return '/patient/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/patient/dashboard',
        builder: (context, state) => const PatientDashboardPage(),
        routes: [
          GoRoute(
            path: 'book',
            builder: (context, state) => const AppointmentBookingPage(),
          ),
        ],
      ),
    ],
  );
});
