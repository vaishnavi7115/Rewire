import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;
  static const LatLng demoLocation = LatLng(17.3850, 78.4867);
  final Set<Marker> markers = {
    Marker(
      markerId: const MarkerId('demo'),
      position: LatLng(17.3855, 78.4867),
      infoWindow: const InfoWindow(
        title: 'Demo Risk Zone',
        snippet: 'Static demo marker',
      ),
    ),
  };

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
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF1FA2C9), width: 1),
                ),
                child: GoogleMap(
                  initialCameraPosition: const CameraPosition(
                    target: demoLocation,
                    zoom: 14,
                  ),
                  zoomControlsEnabled: false,
                  compassEnabled: false,
                  tiltGesturesEnabled: false,
                  scrollGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                  rotateGesturesEnabled: false,
                  markers: markers,
                  onMapCreated: (controller) {
                    mapController = controller;
                  },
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

              // Alert disabled for demo stability
              ElevatedButton(
                onPressed: null,
                child: const Text("Alert Disabled"),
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
