import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart'; // FIX: Required for DateFormat to work
import '../services/location_service.dart';
import '../services/air_quality_service.dart';

class HistoricalChart extends StatefulWidget {
  const HistoricalChart({super.key});

  @override
  State<HistoricalChart> createState() => _HistoricalChartState();
}

class _HistoricalChartState extends State<HistoricalChart> {
  List<FlSpot> _spots = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHistoricalData();
  }

  Future<void> _fetchHistoricalData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final position = await getUserLocation();
      final now = DateTime.now().toUtc();
      final endTimestamp = now.millisecondsSinceEpoch ~/ 1000;
      final startTimestamp =
          now.subtract(const Duration(days: 7)).millisecondsSinceEpoch ~/ 1000;

      final response = await AirQualityService.fetchHistoricalAirQuality(
        lat: position.latitude,
        lon: position.longitude,
        start: startTimestamp,
        end: endTimestamp,
      );

      // Sort chronologically to prevent line drawing errors
      response.sort((a, b) => (a['dt'] as int).compareTo(b['dt'] as int));

      final List<FlSpot> fetchedSpots = response.map((item) {
        return FlSpot(
          (item['dt'] as int).toDouble(),
          (item['main']['aqi'] as int).toDouble(),
        );
      }).toList();

      if (mounted) {
        setState(() {
          _spots = fetchedSpots;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error fetching data: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Using SizedOverflowBox or a constrained Container to prevent Dashboard overflows
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '7-Day Air Quality Trend',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : LineChart(_mainData()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LineChartData _mainData() {
    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 86400 * 2, // Label every 2 days
            getTitlesWidget: (value, meta) {
              final date = DateTime.fromMillisecondsSinceEpoch(
                value.toInt() * 1000,
              );
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  DateFormat('MM/dd').format(date),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 30,
            getTitlesWidget: (value, meta) =>
                Text('${value.toInt()}', style: const TextStyle(fontSize: 10)),
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: _spots,
          isCurved: true,
          color: Colors.blueAccent,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.blueAccent.withOpacity(0.1),
          ),
        ),
      ],
    );
  }
}
