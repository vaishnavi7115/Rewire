import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final supabase = Supabase.instance.client;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  /// 🔥 QUESTIONS (YOURS)
  String q1 = "";
  String q2 = "";
  String q3 = "";
  String q4 = "";
  String q5 = "";
  String q6 = "";
  String q7 = "";
  String q8 = "";
  String q9 = "";
  String q10 = "";

  Future<void> signup() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        q1.isEmpty ||
        q2.isEmpty ||
        q3.isEmpty ||
        q4.isEmpty ||
        q5.isEmpty ||
        q6.isEmpty ||
        q7.isEmpty ||
        q8.isEmpty ||
        q9.isEmpty ||
        q10.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final res = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = res.user;

      if (user != null) {
        await supabase.from('users').insert({
          'id': user.id,
          'name': name,
          'email': email,

          /// 🔥 STORE ALL QUESTIONS
          'sober_duration': q1,
          'past_frequency': q2,
          'rehab_history': q3,
          'current_feeling': q4,
          'stress_frequency': q5,
          'anxiety_expression': q6,
          'trigger_cause': q7,
          'craving_time': q8,
          'nearby_shops': q9,
          'support_system': q10,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Account Created")),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF041C1F),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: h * 0.05),
            const Text(
              "Create Account",
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            SizedBox(height: h * 0.04),
            _input(nameController, "Name"),
            _input(emailController, "Email"),
            _input(passwordController, "Password", isPass: true),
            SizedBox(height: h * 0.03),
            const Text("Psychology Intake",
                style: TextStyle(color: Colors.white, fontSize: 16)),
            SizedBox(height: h * 0.02),
            _radio(
                "How long have you been sober?",
                ["<1 month", "1-6 months", "6-12 months", "1+ year"],
                q1,
                (v) => setState(() => q1 = v)),
            _radio(
                "How often did you consume alcohol before rehab?",
                ["Occasional", "Weekly", "Frequent", "Daily"],
                q2,
                (v) => setState(() => q2 = v)),
            _radio("Have you gone through rehab before?", ["Yes", "No"], q3,
                (v) => setState(() => q3 = v)),
            _radio(
                "How are you currently feeling?",
                ["Good", "Okay", "Stressed", "Anxious"],
                q4,
                (v) => setState(() => q4 = v)),
            _radio(
                "How often do you feel stressed or overwhelmed?",
                ["Rarely", "Sometimes", "Often", "Always"],
                q5,
                (v) => setState(() => q5 = v)),
            _radio("Do you express anxiety or panic?",
                ["Yes", "Sometimes", "No"], q6, (v) => setState(() => q6 = v)),
            _radio(
                "What often causes your trigger?",
                ["Stress", "People", "Loneliness", "Habits"],
                q7,
                (v) => setState(() => q7 = v)),
            _radio(
                "When do cravings usually occur?",
                ["Morning", "Afternoon", "Evening", "Night"],
                q8,
                (v) => setState(() => q8 = v)),
            _radio("Are there alcohol shops/bars near your house?",
                ["Yes", "No"], q9, (v) => setState(() => q9 = v)),
            _radio("Do you have real-time support (friends/family)?",
                ["Yes", "No"], q10, (v) => setState(() => q10 = v)),
            SizedBox(height: h * 0.03),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : signup,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1FA2C9)),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Sign Up"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String hint, {bool isPass = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        obscureText: isPass,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFF0E2C31),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _radio(
      String q, List<String> options, String val, Function(String) onChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(q, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ...options.map((o) => RadioListTile(
              value: o,
              groupValue: val,
              onChanged: (v) => onChange(v!),
              title: Text(o, style: const TextStyle(color: Colors.white)),
              activeColor: const Color(0xFF1FA2C9),
            )),
      ],
    );
  }
}
