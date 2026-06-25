import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'daily_check.dart';
import 'ai_session.dart';
import 'VoiceTherapyScreen.dart';
import 'MeditationScreen.dart';
import 'BreathingScreen.dart';
import 'MindGameScreen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final supabase = Supabase.instance.client;

  late String _currentDate;
  String _userName = "User";
  bool _sessionDoneToday = false;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final weekday = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ][now.weekday - 1];

    final month = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][now.month - 1];

    _currentDate = '$weekday, $month ${now.day}';
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final userData =
          await supabase.from('users').select().eq('id', user.id).single();

      final data = await supabase
          .from('daily_checks')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      bool todayDone = false;

      if (data.isNotEmpty) {
        final today = DateTime.now().toString().substring(0, 10);
        for (var item in data) {
          if ((item['created_at'] ?? "").toString().startsWith(today)) {
            todayDone = true;
            break;
          }
        }
      }

      setState(() {
        _userName = userData['name'] ?? "User";
        _sessionDoneToday = todayDone;
      });
    } catch (e) {
      print("Dashboard error: $e");
    }
  }

  /// 🔥 FEATURE CARD
  Widget featureCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFF0E2C31),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(color: Colors.white),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF041C1F),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AISessionScreen()),
          );
          _loadDashboardData();
        },
        child: const Icon(Icons.add),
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
              SizedBox(height: h * 0.02),

              /// HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, $_userName 👋',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentDate,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E2C31),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule,
                            size: 14, color: Color(0xFF1FA2C9)),
                        const SizedBox(width: 6),
                        Text(
                          _sessionDoneToday
                              ? "Session Completed"
                              : "Session Pending",
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: h * 0.05),

              /// BIG CARD (UNCHANGED)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2C31),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF1FA2C9),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Next Therapy Session',
                      style: TextStyle(
                        color: Color(0xFFB0B0B0),
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '12 April 2026',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1FA2C9),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      '"Small steps every day lead to big changes."',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: h * 0.03),

              /// DAILY CHECK BUTTON (UNCHANGED)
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
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DailyCheckScreen(),
                      ),
                    );
                    _loadDashboardData();
                  },
                  child: const Text(
                    'Start Daily Check',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: h * 0.04),

              /// 🔥 FEATURE GRID (NEW SEXY PART)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.2,
                children: [
                  featureCard("Voice Therapy", Icons.mic, Colors.blue, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => VoiceTherapyScreen()));
                  }),
                  featureCard(
                      "Meditation", Icons.self_improvement, Colors.green, () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => MeditationScreen()));
                  }),
                  featureCard("Breathing", Icons.air, Colors.cyan, () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => BreathingScreen()));
                  }),
                  featureCard("Mind Game", Icons.sports_esports, Colors.purple,
                      () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => MindGameScreen()));
                  }),
                ],
              ),

              SizedBox(height: h * 0.07),
            ],
          ),
        ),
      ),
    );
  }
}
