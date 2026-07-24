import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import screens (to be created)
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/onboarding/onboarding_wizard.dart';
import 'screens/main_layout.dart';
import 'screens/home_screen.dart';
import 'screens/careers_screen.dart';
import 'screens/roadmap_screen.dart';
import 'screens/mentor_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/career_detail_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingWizard(),
    ),
    GoRoute(
      path: '/career/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
        return CareerDetailScreen(careerId: id);
      },
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainLayout(child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/careers',
          builder: (context, state) => const CareersScreen(),
        ),
        GoRoute(
          path: '/roadmap',
          builder: (context, state) => const RoadmapScreen(),
        ),
        GoRoute(
          path: '/mentor',
          builder: (context, state) => const MentorScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);
