import 'package:flutter/material.dart';

class DailyCheckScreen extends StatefulWidget {
  const DailyCheckScreen({super.key});

  @override
  State<DailyCheckScreen> createState() => _DailyCheckScreenState();
}

class _DailyCheckScreenState extends State<DailyCheckScreen> {
  late TextEditingController _cravingController;
  late TextEditingController _moodController;
  late TextEditingController _triggersController;
  int _cravingLevel = 5;

  @override
  void initState() {
    super.initState();
    _cravingController = TextEditingController();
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
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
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
              const SizedBox(height: 8),
              const Text(
                'How are you feeling today?',
                style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0)),
              ),
              SizedBox(height: h * 0.04),

              // Craving level slider
              _buildSectionTitle('Craving Level'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2C31),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'No Cravings',
                          style: TextStyle(
                            color: Color(0xFFB0B0B0),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$_cravingLevel/10',
                          style: const TextStyle(
                            color: Color(0xFF1FA2C9),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Severe',
                          style: TextStyle(
                            color: Color(0xFFB0B0B0),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: _cravingLevel.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: const Color(0xFF1FA2C9),
                      inactiveColor: const Color(0xFF1A3D45),
                      onChanged: (value) {
                        setState(() => _cravingLevel = value.toInt());
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: h * 0.03),

              // Mood description
              _buildSectionTitle('Mood Description'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _moodController,
                hint: 'e.g., Anxious but hopeful',
                maxLines: 3,
              ),
              SizedBox(height: h * 0.03),

              // Triggers
              _buildSectionTitle('Triggers Today'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _triggersController,
                hint: 'e.g., Stressful work meeting',
                maxLines: 3,
              ),
              SizedBox(height: h * 0.05),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1FA2C9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _submitCheckIn,
                  child: const Text(
                    'Submit Check-in',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: h * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF7A7A7A)),
        filled: true,
        fillColor: const Color(0xFF0E2C31),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(14),
      ),
    );
  }

  void _submitCheckIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Check-in submitted successfully!'),
          ],
        ),
        backgroundColor: Color(0xFF1FA2C9),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _cravingController.dispose();
    _moodController.dispose();
    _triggersController.dispose();
    super.dispose();
  }
}
