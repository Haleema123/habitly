import 'package:go_router/go_router.dart';
import 'package:habitly/core/widgets/app_page_transitions_widget.dart';
import 'package:habitly/features/addHabit/presentation/add_habit_screen.dart';
import 'package:habitly/features/auth/presentation/forgot_password_screen.dart';

import 'package:habitly/features/auth/presentation/login_screen.dart';
import 'package:habitly/features/auth/presentation/reset_pass_success_screen.dart';
import 'package:habitly/features/auth/presentation/sign_up_screen.dart';
import 'package:habitly/features/habitDetails/presentation/habit_detail_screen.dart';
import 'package:habitly/features/onboarding/onboarding_screen.dart';
import 'package:habitly/features/profile/presentation/edit_profile_screen.dart';
import 'package:habitly/features/profile/presentation/privacy_policy_screen.dart';
import 'package:habitly/features/splash/splash_screen.dart';

import 'package:habitly/features/skeleton/bottom_navbar.dart';
import 'package:habitly/features/home/presentations/home_screen.dart';
import 'package:habitly/features/stats/presentation/stats_screen.dart';
import 'package:habitly/features/profile/presentation/profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',

  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder: (context, state) =>
          AppPageTransition.build(state: state, child: const SplashScreen()),
    ),

    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: const OnboardingScreen(),
      ),
    ),

    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) =>
          AppPageTransition.build(state: state, child: const LoginScreen()),
    ),

    GoRoute(
      path: '/signup',
      name: 'signup',
      pageBuilder: (context, state) =>
          AppPageTransition.build(state: state, child: const SignUpScreen()),
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgotPassword',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: '/reset-password-success',
      name: 'resetPasswordSuccess',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: ResetPasswordSuccessScreen(email: state.extra as String? ?? ''),
      ),
    ),

    ShellRoute(
      builder: (context, state, child) {
        return BottomNavbar(location: state.uri.path, child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/stats',
          name: 'stats',
          builder: (context, state) => const StatsScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/add-habit',
      name: 'addHabit',
      pageBuilder: (context, state) =>
          AppPageTransition.build(state: state, child: const AddHabitScreen()),
    ),
    GoRoute(
      path: '/edit-habit/:id',
      name: 'editHabit',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: AddHabitScreen(habitId: state.pathParameters['id']),
      ),
    ),
    GoRoute(
      path: '/habit/:id',
      name: 'habitDetail',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: HabitDetailScreen(habitId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/edit-profile',
      name: 'editProfile',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: const EditProfileScreen(),
      ),
    ),
    GoRoute(
      path: '/privacy-policy',
      name: 'privacyPolicy',
      pageBuilder: (context, state) => AppPageTransition.build(
        state: state,
        child: const PrivacyPolicyScreen(),
      ),
    ),
  ],
);
