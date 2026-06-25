import 'package:flutter/material.dart';
import 'dart:math';

class MindGameScreen extends StatefulWidget {
  const MindGameScreen({super.key});

  @override
  _MindGameScreenState createState() => _MindGameScreenState();
}

class _MindGameScreenState extends State<MindGameScreen> {
  double x = 100;
  double y = 200;
  int score = 0;

  void moveCircle() {
    final rand = Random();
    setState(() {
      x = rand.nextDouble() * 300;
      y = rand.nextDouble() * 500;
      score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1117),
      appBar: AppBar(title: Text("Mind Relief Game")),
      body: Stack(
        children: [
          Positioned(
            left: x,
            top: y,
            child: GestureDetector(
              onTap: moveCircle,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: Text(
              "Score: $score",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          )
        ],
      ),
    );
  }
}
