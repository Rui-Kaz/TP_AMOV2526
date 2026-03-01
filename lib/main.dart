import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';

import 'screens/main_screen.dart';
import 'providers/data_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/location_provider.dart';
import 'data/migration_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run database migration on first launch — wrapped in try-catch
  // so the app always launches even if migration fails
  try {
    await MigrationService.migrateIfNeeded();
  } catch (e, stack) {
    debugPrint('=== MIGRATION ERROR ===');
    debugPrint('$e');
    debugPrint('$stack');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DataProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: MaterialApp(
        title: 'Guia Turístico Portugal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('pt', 'PT'),
          Locale('en'),
        ],
        // define que o primeiro ecrã da app é o MainScreen
        home: const MainScreen(),
      ),
    );
  }
}