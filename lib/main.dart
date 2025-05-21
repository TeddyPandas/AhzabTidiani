import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/router.dart';
import 'package:zikr_app/theme.dart';
import 'package:zikr_app/services/notification_service.dart';
import 'package:zikr_app/widgets/error_screen.dart';

void main() async {
  // Ensure that plugin services are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();
    try {
      await Firebase.initializeApp();
    } catch (e) {
      runApp(ErrorScreen(message: 'Failed to initialize Firebase: $e'));
      return;
    }

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase client
  try {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_KEY']!,
    );
  } catch (e) {
    runApp(ErrorScreen(message: 'Failed to initialize Supabase: $e'));
    return;
  }

  // Initialize the notification service
  await NotificationService().init();

  // Run the app wrapped with ProviderScope for state management
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the router from the provider
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Zikr App',
      theme: appTheme,
      routerDelegate: router.routerDelegate,
      routeInformationParser: router.routeInformationParser,
      routeInformationProvider: router.routeInformationProvider,
    );
  }
}

