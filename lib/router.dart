import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zikr_app/screens/home_screen.dart';
import 'package:zikr_app/screens/create_campaign_screen.dart';
import 'package:zikr_app/screens/campaign_details_screen.dart';
import 'package:zikr_app/screens/profile_screen.dart';
import 'package:zikr_app/screens/auth_screen.dart';
import 'package:zikr_app/screens/dashboard_screen.dart';
import 'package:zikr_app/screens/reminder_settings_screen.dart';
import 'package:zikr_app/screens/zikr_calendar_screen.dart';
import 'package:zikr_app/screens/silsila_screen.dart';
import 'package:zikr_app/screens/user_search_screen.dart';
import 'package:zikr_app/screens/wazifa_places_screen.dart';
import 'package:zikr_app/providers/auth_provider.dart';
import 'package:zikr_app/widgets/error_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return authState.when(
            data: (user) => user != null ? const HomeScreen() : const AuthScreen(),
            loading: () => const CircularProgressIndicator(),
            error: (error, stackTrace) => ErrorScreen(message: error.toString()),
          );
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/create-campaign',
        builder: (context, state) => const CreateCampaignScreen(),
      ),
      GoRoute(
        path: '/campaign/:id',
        builder: (context, state) => CampaignDetailsScreen(
          campaignId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/reminders',
        builder: (context, state) => const ReminderSettingsScreen(),
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => const ZikrCalendarScreen(),
      ),
      GoRoute(
        path: '/wazifa-places',
        builder: (context, state) => const WazifaPlacesScreen(),
      ),
      GoRoute(
        path: '/silsila',
        builder: (context, state) => SilsilaScreen(),
      ),
      GoRoute(
        path: '/user-search',
        builder: (context, state) => const UserSearchScreen(),
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = authState.asData?.value != null;
      final isGoingToLogin = state.matchedLocation == '/auth';
      if (!isLoggedIn && !isGoingToLogin) {
        return '/auth';
      } else if (isLoggedIn && isGoingToLogin) {
        return '/';
      } else {
        return null;
      }
    },

    // Add an error route to handle navigation errors.
    errorBuilder: (context, state) => ErrorScreen(message: state.error.toString()),
  );
});

