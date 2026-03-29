import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'screens/onboarding.dart';

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF041C1F),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF041C1F),
          elevation: 0,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF1FA2C9),
          foregroundColor: Colors.white,
        ),
      ),
      home: const OnboardingScreen(),
    );
  }
}
