import 'package:flutter/material.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF041C1F),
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
              const Text(
                'Risk Zone Map',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: const [
                  Icon(Icons.warning_rounded, color: Colors.red, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'High-risk areas detected near you',
                    style: TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
                  ),
                ],
              ),
              SizedBox(height: h * 0.035),

              // Map container with risk zones
              Container(
                height: 380,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2C31),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF1FA2C9), width: 1),
                ),
                child: Stack(
                  children: [
                    // Background
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0E2C31), Color(0xFF071F23)],
                        ),
                      ),
                    ),
                    // Risk zone indicators
                    Positioned(
                      top: 60,
                      left: 40,
                      child: _riskZoneMarker('Downtown', 'High Risk'),
                    ),
                    Positioned(
                      top: 100,
                      right: 50,
                      child: _riskZoneMarker('North Ave Bar', 'High Risk'),
                    ),
                    Positioned(
                      top: 200,
                      left: 80,
                      child: _riskZoneMarker('Main Street', 'Medium Risk'),
                    ),
                    Positioned(
                      bottom: 60,
                      right: 70,
                      child: _riskZoneMarker('West District', 'Medium Risk'),
                    ),
                    // User location
                    Positioned(
                      top: 180,
                      left: 160,
                      child: Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF1FA2C9),
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'You',
                            style: TextStyle(
                              color: Color(0xFF1FA2C9),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: h * 0.03),

              // Legend
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2C31),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Risk Zone Legend',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _legendItem(
                      Colors.red,
                      'High Risk Zones',
                      'Alcohol-related establishments',
                    ),
                    const SizedBox(height: 10),
                    _legendItem(
                      Colors.orange,
                      'Medium Risk Zones',
                      'Social gathering areas',
                    ),
                    const SizedBox(height: 10),
                    _legendItem(
                      const Color(0xFF1FA2C9),
                      'Your Location',
                      'Current position',
                    ),
                  ],
                ),
              ),
              SizedBox(height: h * 0.04),

              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2C31),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF1FA2C9), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_rounded,
                      color: Color(0xFF1FA2C9),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Stay Safe',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Avoid high-risk zones. Plan ahead for your safety.',
                            style: TextStyle(
                              color: Color(0xFFB0B0B0),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: h * 0.06),
            ],
          ),
        ),
      ),
    );
  }

  Widget _riskZoneMarker(String name, String riskLevel) {
    return Column(
      children: [
        Icon(
          Icons.location_on_rounded,
          color: riskLevel == 'High Risk' ? Colors.red : Colors.orange,
          size: 32,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: riskLevel == 'High Risk'
                ? Colors.red.withOpacity(0.2)
                : Colors.orange.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            name,
            style: TextStyle(
              color: riskLevel == 'High Risk' ? Colors.red : Colors.orange,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
