import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/home_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/alert_screen.dart';
import 'services/firebase_service.dart';
import 'services/location_service.dart';
import 'services/messaging_service.dart';
import 'services/recording_service.dart';
import 'services/wearable_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env", isOptional: true);
  await FirebaseService.initializeFirebase();

  runApp(const WomenSafetyApp());
}

class WomenSafetyApp extends StatelessWidget {
  const WomenSafetyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData baseTheme = ThemeData(
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFD32F2F),
        secondary: Color(0xFFFFFFFF),
        tertiary: Color(0xFFFBC02D),
      ),
      useMaterial3: true,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.roboto(),
        bodyMedium: GoogleFonts.roboto(),
        bodySmall: GoogleFonts.roboto(),
        labelLarge: GoogleFonts.roboto(fontWeight: FontWeight.w600),
      ),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        Provider(create: (_) => LocationService()),
        Provider(create: (_) => MessagingService()),
        Provider(create: (_) => RecordingService()),
        Provider(create: (_) => WearableService()),
      ],
      child: MaterialApp(
        title: 'Women Safety Smart Assistant',
        theme: baseTheme,
        routes: {
          '/': (_) => const HomeScreen(),
          ContactsScreen.routeName: (_) => const ContactsScreen(),
          SettingsScreen.routeName: (_) => const SettingsScreen(),
          AlertScreen.routeName: (_) => const AlertScreen(),
        },
      ),
    );
  }
}
