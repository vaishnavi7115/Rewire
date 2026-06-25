import 'package:flutter/material.dart';
import 'dart:async';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  _MeditationScreenState createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  int seconds = 300; // 5 min
  Timer? timer;
  bool started = false;

  void startTimer() {
    if (started) return;

    setState(() => started = true);

    timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (seconds > 0) {
        setState(() => seconds--);
      } else {
        t.cancel();

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Session Complete 🧘"),
            content: Text("Great job! You completed meditation."),
          ),
        );
      }
    });
  }

  String formatTime() {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1117),
      appBar: AppBar(title: Text("Meditation")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(formatTime(),
                style: TextStyle(fontSize: 42, color: Colors.white)),
            SizedBox(height: 20),
            if (!started)
              ElevatedButton(
                onPressed: startTimer,
                child: Text("Start Session"),
              ),
            if (started)
              Text(
                "Session in progress...",
                style: TextStyle(color: Colors.grey),
              )
          ],
        ),
      ),
    );
  }
}
