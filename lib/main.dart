import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/onboarding.dart';

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tjsoivkbsadzxdcxvmzw.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRqc29pdmtic2FkenhkY3h2bXp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUyNDI0NDEsImV4cCI6MjA5MDgxODQ0MX0.xTvqSMlrvMuCOSfkX5X-DO4O0GCqn4Aj4T8fiNZgHhs',
  );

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
