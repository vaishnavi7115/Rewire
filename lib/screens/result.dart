import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final double craving;
  final String mood;

  const ResultScreen({super.key, required this.craving, required this.mood});

  String risk() {
    if (craving > 7 && mood == "Stressed") return "High Risk";
    if (craving > 4) return "Medium Risk";
    return "Low Risk";
  }

  String suggestion() {
    if (craving > 7) return "Take deep breaths.";
    if (mood == "Stressed") return "Try grounding.";
    return "Stay consistent!";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Result")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Risk: ${risk()}", style: const TextStyle(fontSize: 24)),

              const SizedBox(height: 20),

              Text(suggestion(), style: const TextStyle(fontSize: 18)),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("Done"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
