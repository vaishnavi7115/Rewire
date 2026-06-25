import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'ResultScreen.dart';

class VoiceTherapyScreen extends StatefulWidget {
  const VoiceTherapyScreen({super.key});

  @override
  _VoiceTherapyScreenState createState() => _VoiceTherapyScreenState();
}

class _VoiceTherapyScreenState extends State<VoiceTherapyScreen> {
  late stt.SpeechToText _speech;
  bool isListening = false;
  String text = "Tap mic and start speaking...";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // 🎤 START LISTENING
  void startListening() async {
    bool available = await _speech.initialize(
      onStatus: (status) => print("STATUS: $status"),
      onError: (error) => print("ERROR: $error"),
    );

    print("Speech available: $available");

    if (available) {
      setState(() => isListening = true);

      _speech.listen(
        onResult: (result) {
          print("TEXT: ${result.recognizedWords}");
          setState(() {
            text = result.recognizedWords;
          });
        },
      );
    }
  }

  // 🛑 STOP + SEND
  void stopListening() async {
    await _speech.stop();
    setState(() => isListening = false);

    sendToBackend();
  }

  // 🚀 BACKEND CALL
  Future<void> sendToBackend() async {
    try {
      print("Sending to backend: $text");

      final response = await http.post(
        Uri.parse("http://192.168.1.59:5000/voice-session"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );

      print("Response: ${response.body}");

      final data = jsonDecode(response.body);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(data: data),
        ),
      );
    } catch (e) {
      print("ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: Color(0xFF161B22),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Voice Therapy"),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: AnimatedContainer(
              duration: Duration(milliseconds: 500),
              width: isListening ? 120 : 90,
              height: isListening ? 120 : 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isListening ? Colors.red : Colors.blue,
                boxShadow: [
                  if (isListening)
                    BoxShadow(
                      color: Colors.red.withOpacity(0.6),
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                ],
              ),
              child: Icon(Icons.mic, color: Colors.white, size: 40),
            ),
          ),
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              text,
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              print("BUTTON CLICKED");

              if (isListening) {
                stopListening();
              } else {
                startListening();
              }
            },
            child: Text(isListening ? "Stop" : "Start"),
          )
        ],
      ),
    );
  }
}
