
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/splash_screen.dart';
import 'constants/app_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hnycazienbhtpxzfeijc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhueWNhemllbmJodHB4emZlaWpjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTI3MDM1ODUsImV4cCI6MjEwODI3OTU4NX0.TFTtCjiz06jqX9P87ftdwAcUK2BjkI44DQHl45y1f08',
  );

  runApp(const AspirakuApp());
}

class AspirakuApp extends StatelessWidget {
  const AspirakuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: AppFonts.family,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(),
    );
  }
}
