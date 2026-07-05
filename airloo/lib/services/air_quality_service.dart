import 'dart:convert';
import 'package:http/http.dart' as http;

class AirQualityService {
  // Your active API key integrated from your screenshot
  static const String _apiKey = '4054136c44d88b19797b65db844fb5c5';

  /// Fetches CURRENT air quality data
  static Future<Map<String, dynamic>> fetchAirQuality(
    double lat,
    double lon,
  ) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$_apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key.');
    } else if (response.statusCode == 429) {
      throw Exception('API rate limit exceeded.');
    } else if (response.statusCode == 404) {
      throw Exception('Location not found.');
    } else {
      throw Exception(
        'Failed to load air quality data: ${response.statusCode}',
      );
    }
  }

  /// FIXED: Added the missing fetchHistoricalAirQuality method.
  /// This uses NAMED parameters to match the call in your dashboard_page.dart.
  static Future<List<Map<String, dynamic>>> fetchHistoricalAirQuality({
    required double lat,
    required double lon,
    required int start,
    required int end,
  }) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/air_pollution/history?lat=$lat&lon=$lon&start=$start&end=$end&appid=$_apiKey',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['list'] != null) {
          return List<Map<String, dynamic>>.from(data['list']);
        }
        return [];
      } else {
        print('Historical API Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception in fetchHistoricalAirQuality: $e');
      return [];
    }
  }
}
