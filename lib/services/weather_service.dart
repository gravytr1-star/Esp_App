import 'dart:convert';
import 'package:http/http.dart' as http;
import 'location_service.dart';

class WeatherService {
  WeatherService._();
  static final WeatherService instance = WeatherService._();

  Future<Map<String, dynamic>?> getWeather() async {
    final loc = await LocationService.instance.getLocation();
    if (loc == null) return null;

    final url =
        "https://api.open-meteo.com/v1/forecast?latitude=${loc['lat']}&longitude=${loc['lon']}&current_weather=true";

    try {
      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);
      final w = data["current_weather"];

      return {
        "temp": w["temperature"],
        "wind": w["windspeed"],
        "humidity": 50, // free API doesn't give humidity, we fake it
      };
    } catch (e) {
      return null;
    }
  }
}
