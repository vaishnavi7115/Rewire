import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class DailyCheckScreen extends StatefulWidget {
  const DailyCheckScreen({super.key});

  @override
  State<DailyCheckScreen> createState() => _DailyCheckScreenState();
}

class _DailyCheckScreenState extends State<DailyCheckScreen> {
  late TextEditingController _moodController;
  late TextEditingController _triggersController;

  int _cravingLevel = 5;

  String getBaseUrl() {
    if (kIsWeb) {
      return "http://localhost:5000";
    } else {
      return "http://10.0.2.2:5000";
    }
  }

  @override
  void initState() {
    super.initState();
    _moodController = TextEditingController();
    _triggersController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF041C1F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF041C1F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daily Check-in',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.05,
            vertical: h * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How are you feeling today?',
                style: TextStyle(color: Color(0xFFB0B0B0)),
              ),

              SizedBox(height: h * 0.04),

              /// 🔥 Craving Slider
              const Text("Craving Level",
                  style: TextStyle(color: Colors.white)),

              const SizedBox(height: 10),

              Slider(
                value: _cravingLevel.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: const Color(0xFF1FA2C9),
                onChanged: (value) {
                  setState(() => _cravingLevel = value.toInt());
                },
              ),

              Text("$_cravingLevel / 10",
                  style: const TextStyle(color: Colors.white)),

              SizedBox(height: h * 0.03),

              /// 🔥 Mood
              const Text("Mood Description",
                  style: TextStyle(color: Colors.white)),

              const SizedBox(height: 10),

              TextField(
                controller: _moodController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "e.g. anxious but hopeful",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),

              SizedBox(height: h * 0.03),

              /// 🔥 Triggers
              const Text("Triggers Today",
                  style: TextStyle(color: Colors.white)),

              const SizedBox(height: 10),

              TextField(
                controller: _triggersController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "e.g. work pressure",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),

              SizedBox(height: h * 0.05),

              /// 🔥 SUBMIT BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1FA2C9),
                  ),
                  onPressed: () async {
                    await _submitCheckIn();
                  },
                  child: const Text("Submit Check-in"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔥 MAIN FIXED FUNCTION
  Future<void> _submitCheckIn() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    int score = 70; 
    try {
      final url = Uri.parse('${getBaseUrl()}/predict-score');

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "craving": _cravingLevel,
              "mood": _moodController.text.trim(),
              "triggers": _triggersController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        score = data["score"];
      }
    } catch (e) {
      print("API failed → using fallback score");
    }

    try {
      await Supabase.instance.client.from('daily_checks').insert({
        'user_id': user.id,
        'craving_level': _cravingLevel,
        'mood_text': _moodController.text.trim(),
        'triggers': _triggersController.text.trim(),
        'date': DateTime.now().toIso8601String(),
        'score': score,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Check-in saved successfully ✅")),
      );

      Navigator.pop(context);
    } catch (e) {
      print("DB ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save ❌")),
      );
    }
  }

  @override
  void dispose() {
    _moodController.dispose();
    _triggersController.dispose();
    super.dispose();
  }
}
