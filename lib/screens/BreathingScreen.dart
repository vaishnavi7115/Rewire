import 'package:flutter/material.dart';
import 'dart:async';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  _BreathingScreenState createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String phase = "Inhale";
  int seconds = 60; // 1 min session

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    )..repeat(reverse: true);

    startBreathing();
  }

  void startBreathing() {
    Timer.periodic(Duration(seconds: 4), (timer) {
      setState(() {
        phase = phase == "Inhale" ? "Exhale" : "Inhale";
        seconds -= 4;
      });

      if (seconds <= 0) {
        timer.cancel();
        _controller.stop();

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Done 🌬️"),
            content: Text("Breathing session completed"),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1117),
      appBar: AppBar(title: Text("Breathing Exercise")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: Tween(begin: 0.8, end: 1.3).animate(_controller),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              phase,
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
