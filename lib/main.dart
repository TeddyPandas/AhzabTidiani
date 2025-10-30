import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/router.dart'; // Import the router provider
import 'package:supabase_flutter/supabase_flutter.dart'; // Import Supabase
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import flutter_dotenv

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load the .env file
  await dotenv.load(fileName: ".env");

  // Initialize Supabase with environment variables
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // exemple rapide à exécuter une seule fois pour vérifier la connexion
  final client = Supabase.instance.client;
  final res = await client.from('campaigns').select().limit(1);
  print('campaigns sample: $res');

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(routerProvider); // Watch the routerProvider

    return MaterialApp.router(
      title: 'Zikr App',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      routerConfig:
          goRouter, // Use routerConfig instead of routes and initialRoute
    );
  }
}
