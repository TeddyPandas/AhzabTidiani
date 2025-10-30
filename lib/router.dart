import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zikr_app/screens/home_screen.dart';
import 'package:zikr_app/screens/create_campaign_screen.dart';
import 'package:zikr_app/screens/campaign_details_screen.dart';
import 'package:zikr_app/screens/dashboard_screen.dart';
import 'package:zikr_app/screens/reminder_settings_screen.dart';
import 'package:zikr_app/screens/zikr_calendar_screen.dart';
import 'package:zikr_app/screens/wazifa_places_screen.dart';
import 'package:zikr_app/screens/silsila_screen.dart'; // Import the new SilsilaScreen
import 'package:zikr_app/screens/silsila_details_screen.dart'; // Import SilsilaDetailsScreen
import 'package:zikr_app/widgets/error_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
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
        builder: (context, state) => const SilsilaScreen(),
      ),
      GoRoute(
        path: '/silsila-details/:id',
        builder: (context, state) => SilsilaDetailsScreen(
          silsilaId: state.pathParameters['id']!,
        ),
      ),
    ],
    // Add an error route to handle navigation errors.
    errorBuilder: (context, state) => ErrorScreen(message: state.error.toString()),
  );
});
