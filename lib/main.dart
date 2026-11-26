
import 'package:flutter/material.dart';
import 'preview_role.dart';
import 'constants/app_fonts.dart';

void main() {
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
  home: const PreviewRole(),
);
  }
}
