import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../main.dart';

class AISessionScreen extends StatefulWidget {
  const AISessionScreen({super.key});

  @override
  State<AISessionScreen> createState() => _AISessionScreenState();
}

class _AISessionScreenState extends State<AISessionScreen> {
  final List<String> _questions = [
    'How are you feeling today?',
    'What triggered cravings this week?',
    'Did you complete your exercises?',
    'Rate your mood (1-10)',
    'One positive thing this week?',
  ];

  int _currentQuestion = 0;
  final List<String> _answers = [];
  File? _capturedImage;
  String _detectedMood = '';
  bool _showCamera = false;

  late TextEditingController _controller;

  CameraController? _cameraController;
  bool _isCameraReady = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cam = cameras.length > 1 ? cameras[1] : cameras[0];

    _cameraController = CameraController(
      cam,
      ResolutionPreset.low,
      enableAudio: false,
    );

    await _cameraController!.initialize();

    if (mounted) {
      setState(() => _isCameraReady = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF041C1F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF041C1F),
        elevation: 0,
        title: const Text("AI Session"),
      ),
      body: _capturedImage != null
          ? _resultView()
          : (_showCamera ? _cameraView() : _questionView()),
    );
  }

  /// 🧠 QUESTIONS
  Widget _questionView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            _questions[_currentQuestion],
            style: const TextStyle(fontSize: 18),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Type answer...",
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _next,
            child: Text(
              _currentQuestion == _questions.length - 1
                  ? "Open Camera"
                  : "Next",
            ),
          ),
        ],
      ),
    );
  }

  void _next() {
    _answers.add(_controller.text);
    _controller.clear();

    if (_currentQuestion == _questions.length - 1) {
      setState(() => _showCamera = true);
    } else {
      setState(() => _currentQuestion++);
    }
  }

  /// 📸 CAMERA
  Widget _cameraView() {
    return Column(
      children: [
        Expanded(
          child: _isCameraReady
              ? AspectRatio(
                  aspectRatio: _cameraController!.value.aspectRatio,
                  child: CameraPreview(_cameraController!),
                )
              : const Center(child: CircularProgressIndicator()),
        ),

        ElevatedButton(onPressed: _capture, child: const Text("Capture")),
      ],
    );
  }

  Future<void> _capture() async {
    final file = await _cameraController!.takePicture();
    _capturedImage = File(file.path);

    _analyze();

    setState(() {});
  }

  /// 🧠 RESULT
  Widget _resultView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.file(_capturedImage!, height: 200),

          const SizedBox(height: 20),

          Text(
            "Mood: $_detectedMood",
            style: const TextStyle(fontSize: 20, color: Color(0xFF1FA2C9)),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              setState(() {
                _capturedImage = null;
                _showCamera = false;
              });
            },
            child: const Text("Retake"),
          ),
        ],
      ),
    );
  }

  /// 🧠 FAKE AI
  void _analyze() {
    final text = _answers.join(" ").toLowerCase();

    if (text.contains("happy")) {
      _detectedMood = "Happy 😊";
    } else if (text.contains("stress")) {
      _detectedMood = "Stressed 😟";
    } else {
      _detectedMood = "Neutral 😐";
    }
  }
}
