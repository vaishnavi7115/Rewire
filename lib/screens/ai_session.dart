import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../main.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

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

  String _stressLevel = '';
  List<String> _exercises = [];

  bool _showCamera = false;
  bool _isCapturing = false;
  bool _isAnalyzing = false;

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
    if (cameras.isEmpty) return;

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

  /// QUESTIONS (UNCHANGED UI)
  Widget _questionView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(_questions[_currentQuestion],
              style: const TextStyle(fontSize: 18)),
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

  /// CAMERA (UNCHANGED)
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
    if (_isCapturing ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return;
    }

    _isCapturing = true;

    try {
      final file = await _cameraController!.takePicture();
      _capturedImage = File(file.path);

      setState(() => _isAnalyzing = true);

      await _analyze();
    } catch (e) {
      print('Capture error: $e');
    } finally {
      _isCapturing = false;
      if (mounted) setState(() {});
    }
  }

  /// 🔥 REAL FRONTEND ML (NO RANDOM, NO BACKEND)
  Future<void> _analyze() async {
    try {
      final inputImage = InputImage.fromFile(_capturedImage!);

      final faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          enableClassification: true,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        _stressLevel = "Medium";
        _exercises = ["Face not detected properly"];
      } else {
        final face = faces.first;
        final smile = face.smilingProbability ?? 0;

        print("Smile probability: $smile");

        if (smile > 0.6) {
          _stressLevel = "Low";
          _exercises = [
            "Keep up the positivity 💪",
            "Stay consistent",
            "Great mindset!"
          ];
        } else if (smile < 0.3) {
          _stressLevel = "High";
          _exercises = [
            "Take deep breaths",
            "Relax your mind",
            "Talk to someone"
          ];
        } else {
          _stressLevel = "Medium";
          _exercises = [
            "Take a short break",
            "Do light stretching",
            "Reset your focus"
          ];
        }
      }

      await faceDetector.close();
    } catch (e) {
      print("ML ERROR: $e");

      _stressLevel = "Medium";
      _exercises = ["Try again"];
    }

    setState(() {
      _isAnalyzing = false;
    });
  }

  /// RESULT UI (UNCHANGED)
  Widget _resultView() {
    if (_isAnalyzing) {
      return const Center(child: CircularProgressIndicator());
    }

    final motivational = _getMotivationalMessage(_stressLevel);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  Image.file(_capturedImage!, height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 25),
            Text(
              "Stress Level: $_stressLevel",
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              motivational,
              style: const TextStyle(color: Colors.greenAccent),
            ),
            const SizedBox(height: 20),
            ..._exercises.map((e) => Text(
                  "• $e",
                  style: const TextStyle(color: Colors.white),
                )),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _capturedImage = null;
                  _showCamera = false;
                  _answers.clear();
                  _currentQuestion = 0;
                });
              },
              child: const Text("Retake"),
            ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalMessage(String stressLevel) {
    if (stressLevel.toLowerCase().contains('low')) {
      return '✨ Great job! Keep up the positive momentum!';
    } else if (stressLevel.toLowerCase().contains('medium')) {
      return '💪 You\'re doing well. Stay focused!';
    } else if (stressLevel.toLowerCase().contains('high')) {
      return '🆘 Take a breath. You got this!';
    }
    return '';
  }
}
