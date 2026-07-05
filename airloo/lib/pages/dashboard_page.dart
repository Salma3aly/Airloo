import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_service.dart';
import '../services/air_quality_service.dart';
import '../models/health_profile.dart';
import 'profile_page.dart';

// --- WIDGETS FOR MODULARITY (Defined below the main State class) ---

class DashboardPage extends StatefulWidget {
  final HealthProfile healthProfile;

  const DashboardPage({super.key, required this.healthProfile});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Existing state variables
  String status = 'Loading...';
  Map<String, dynamic>? airData;
  int? healthRiskIndex;
  String adviceText = "Fetching personalized advice...";
  LatLng? userLocation;
  List<CircleMarker> aqiCircles = [];

  // Existing methods (simplified for the new widgets)
  @override
  void initState() {
    super.initState();
    loadAirQuality();
  }

  Future<void> loadAirQuality() async {
    // (Keep your existing loadAirQuality logic)
    setState(() {
      status = 'Fetching location and air quality...';
      airData = null;
      healthRiskIndex = null;
      adviceText = "Fetching personalized advice...";
    });

    try {
      final position = await getUserLocation();
      final lat = position.latitude;
      final lon = position.longitude;

      setState(() {
        userLocation = LatLng(lat, lon);
      });

      final data = await AirQualityService.fetchAirQuality(lat, lon);
      final int aqi = data['list'][0]['main']['aqi'];

      _createAqiCircles(lat, lon, aqi);

      // Simulate a health risk index, since the calculation is in another file
      int mockHealthRisk = widget.healthProfile.calculateHealthRiskIndex(aqi);

      setState(() {
        airData = data;
        status = 'Air quality data loaded';
        healthRiskIndex = mockHealthRisk; // Use your actual logic here
        adviceText = _getPersonalizedAdvice(healthRiskIndex!, aqi);
      });
    } catch (e) {
      setState(() {
        status =
            'Unable to load air quality data. Please check your connection or location settings.';
        airData = null;
        healthRiskIndex = null;
        adviceText = "An error occurred. Check the status for details.";
      });
    }
  }

  void _createAqiCircles(double lat, double lon, int aqi) {
    aqiCircles = [
      CircleMarker(
        point: LatLng(lat, lon),
        color: _getAqiColor(aqi).withOpacity(0.5),
        borderColor: _getAqiColor(aqi),
        borderStrokeWidth: 2,
        radius: 1000,
        useRadiusInMeter: true,
      ),
    ];
  }

  Color _getAqiColor(int aqi) {
    switch (aqi) {
      case 1:
        return const Color(0xFF81B29A); // Good (Greenish)
      case 2:
        return const Color(0xFF42A5F5); // Fair (Light Blue)
      case 3:
        return const Color(0xFFE9C46A); // Moderate (Yellowish)
      case 4:
        return const Color(0xFFF4A261); // Poor (Orange)
      case 5:
        return const Color(0xFFE76F51); // Very Poor (Reddish)
      default:
        return Colors.grey.shade700;
    }
  }

  String getAqiStatus(int aqi) {
    if (aqi == 1) return "Good";
    if (aqi == 2) return "Fair";
    if (aqi == 3) return "Moderate";
    if (aqi == 4) return "Poor";
    if (aqi == 5) return "Very Poor";
    return "Unknown";
  }

  String _getPersonalizedAdvice(int riskIndex, int aqi) {
    // (Keep your existing advice logic)
    if (riskIndex <= 30) {
      return "The air quality is good and your personalized health risk is low. You can enjoy outdoor activities as you normally would.";
    } else if (riskIndex <= 60) {
      return "The air quality is moderate. Sensitive individuals like you should consider reducing prolonged or strenuous outdoor activities.";
    } else {
      return "The air quality is unhealthy, and your health risk is high. It is strongly recommended to stay indoors and avoid outdoor exertion.";
    }
  }

  Color getRiskColor(int risk) {
    // (Keep your existing risk color logic)
    if (risk <= 30) {
      return const Color(0xFF81B29A);
    } else if (risk <= 60) {
      return const Color(0xFFE9C46A);
    } else {
      return const Color(0xFFE76F51);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aqi = airData?['list']?[0]?['main']?['aqi'];
    final components = airData?['list']?[0]?['components'];
    final userName = widget.healthProfile.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: _buildTopNavigationBar(userName),
      ),
      body: airData == null || userLocation == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF2C3E50)),
                  const SizedBox(height: 20),
                  Text(
                    status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF2C3E50)),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // LEFT COLUMN (Air Quality, Map)
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            // 1. Air Quality Gauge (Top Left Card)
                            AirQualityGaugeCard(
                              aqi: aqi!,
                              aqiColor: _getAqiColor(aqi),
                              aqiStatus: getAqiStatus(aqi),
                              components: components,
                              onRefresh: loadAirQuality,
                            ),
                            const SizedBox(height: 24),
                            // 2. Surrounding Areas Map (Bottom Left Card)
                            SurroundingAreasMap(
                              userLocation: userLocation!,
                              aqiCircles: aqiCircles,
                              getAqiColor: _getAqiColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),

                      // RIGHT COLUMN (Metrics, Health Advice, Chart)
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: [
                            // 3. Pollutant Metrics (Top Right)
                            PollutantMetricsCard(components: components),
                            const SizedBox(height: 24),
                            // 4. Health Alert Card
                            HealthAlertCard(
                              healthRiskIndex: healthRiskIndex!,
                              riskColor: getRiskColor(healthRiskIndex!),
                              adviceText: adviceText,
                              healthProfile: widget.healthProfile,
                            ),
                            const SizedBox(height: 24),
                            // 5. Air Quality Chart (Placeholder)
                            const AirQualityChart(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  // Extracted Widgets for a clean build method

  Widget _buildTopNavigationBar(String userName) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 4,
      toolbarHeight: 60,
      title: Image.asset(
        'assets/images/airloo_text.png',
        height: 30, // Adjusted for a cleaner look
        errorBuilder: (context, error, stackTrace) {
          return const Text(
            'Airloo',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          );
        },
      ),
      actions: [
        Center(
          child: Text(
            userName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            );
          },
          icon: ClipOval(
            child: Image.asset(
              'assets/images/image_edaf15.jpg',
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.account_circle,
                  size: 36,
                  color: Color(0xFF3498DB),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

// ------------------------------------------------------------------
// --- MODULAR WIDGETS FOR THE DASHBOARD LAYOUT (New/Refactored) ---
// ------------------------------------------------------------------

class AirQualityGaugeCard extends StatelessWidget {
  final int aqi;
  final Color aqiColor;
  final String aqiStatus;
  final Map<String, dynamic>? components;
  final VoidCallback onRefresh;

  const AirQualityGaugeCard({
    required this.aqi,
    required this.aqiColor,
    required this.aqiStatus,
    this.components,
    required this.onRefresh,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final pm25 = components?['pm2_5'];
    final pm10 = components?['pm10'];

    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Air Quality Dashboard',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: onRefresh,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual Gauge (Left Side of Card)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: aqiColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Current Location',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF34495E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 120, // Increased size slightly
                      height: 120,
                      decoration: BoxDecoration(
                        color: aqiColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: aqiColor.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$aqi',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'AQI',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      aqiStatus,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 32),

                // Metrics List (Right Side of Card)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMetricItem(
                        'PM2.5',
                        pm25,
                        'µg/m³',
                        aqiColor.withOpacity(0.2),
                      ),
                      _buildMetricItem(
                        'PM10',
                        pm10,
                        'µg/m³',
                        aqiColor.withOpacity(0.2),
                      ),
                      _buildMetricItem(
                        'O3',
                        components?['o3'],
                        'µg/m³',
                        Colors.grey.shade100,
                      ),
                      _buildMetricItem(
                        'NO2',
                        components?['no2'],
                        'µg/m³',
                        Colors.grey.shade100,
                      ),
                      Text(
                        'Last Updated: ${DateTime.now().toString().substring(0, 10)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    String title,
    dynamic value,
    String unit,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            Text(
              '${value != null ? value.toStringAsFixed(2) : 'N/A'} $unit',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF3498DB),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SurroundingAreasMap extends StatelessWidget {
  final LatLng userLocation;
  final List<CircleMarker> aqiCircles;
  final Color Function(int aqi) getAqiColor;

  const SurroundingAreasMap({
    required this.userLocation,
    required this.aqiCircles,
    required this.getAqiColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Surrounding Areas',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 350, // Increased height for better visibility
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(center: userLocation, zoom: 13.0),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.airloo',
                    ),
                    CircleLayer(circles: aqiCircles),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: userLocation,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAqiLegendItem(1, 'Good', getAqiColor(1)),
                _buildAqiLegendItem(3, 'Moderate', getAqiColor(3)),
                _buildAqiLegendItem(5, 'Unhealthy', getAqiColor(5)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAqiLegendItem(int aqi, String status, Color color) {
    return Column(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: 4),
        Text(
          '$aqi: $status',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class PollutantMetricsCard extends StatelessWidget {
  final Map<String, dynamic>? components;

  const PollutantMetricsCard({this.components, super.key});

  @override
  Widget build(BuildContext context) {
    // These are placeholders for the new layout.
    // The main dashboard card already shows the key PM metrics.
    // This new card will show other less critical metrics to fill the space.

    final metrics = [
      {
        'title': 'Carbon Monoxide (CO)',
        'value': components?['co'],
        'unit': 'µg/m³',
        'icon': Icons.car_repair,
      },
      {
        'title': 'Sulphur Dioxide (SO2)',
        'value': components?['so2'],
        'unit': 'µg/m³',
        'icon': Icons.cloud,
      },
      {
        'title': 'Ammonia (NH3)',
        'value': components?['nh3'],
        'unit': 'µg/m³',
        'icon': Icons.thermostat,
      },
    ];

    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Other Pollutant Metrics',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            ...metrics.map(
              (metric) => _buildMetricItem(
                metric['title'] as String,
                metric['value'],
                metric['unit'] as String,
                metric['icon'] as IconData,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    String title,
    dynamic value,
    String unit,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF3498DB), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                Text(
                  '${value != null ? value.toStringAsFixed(2) : 'N/A'} $unit',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HealthAlertCard extends StatelessWidget {
  final int healthRiskIndex;
  final Color riskColor;
  final String adviceText;
  final HealthProfile healthProfile;

  const HealthAlertCard({
    required this.healthRiskIndex,
    required this.riskColor,
    required this.adviceText,
    required this.healthProfile,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    String riskStatus = healthRiskIndex <= 30
        ? 'Low'
        : healthRiskIndex <= 60
        ? 'Moderate'
        : 'High';

    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personalized Health Alert',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: riskColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: riskColor, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Current Health Risk: $riskStatus',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: riskColor,
                    ),
                  ),
                  Text(
                    'Risk Index: $healthRiskIndex',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: riskColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              adviceText,
              style: const TextStyle(fontSize: 14, color: Color(0xFF34495E)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                // Navigate to a more detailed recommendation screen
              },
              child: const Text('View Detailed Recommendations'),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder for the chart - You need a charting library for this (e.g., fl_chart)
class AirQualityChart extends StatelessWidget {
  const AirQualityChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        height: 250,
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '24-Hour Air Quality Trend (PM2.5)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 10),
            // Placeholder for Chart
            Expanded(
              child: Center(
                child: Text(
                  'Chart Placeholder - Use a library like `fl_chart` here.',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
