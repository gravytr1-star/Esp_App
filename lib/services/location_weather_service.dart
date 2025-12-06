import 'dart:convert';
import 'package:http/http.dart' as http;
import 'location_service.dart';

class LocationWeatherService {
  LocationWeatherService._();
  static final LocationWeatherService instance = LocationWeatherService._();

  Future<Map<String, dynamic>?> getWeather() async {
    final loc = await LocationService.instance.getLocation();
    if (loc == null) return null;

    final lat = loc['lat'];
    final lon = loc['lon'];

    final url =
        "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true";

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) return null;

      final data = json.decode(res.body);
      final w = data["current_weather"];

      return {
        "temperature": w["temperature"],
        "windspeed": w["windspeed"],
        "weathercode": w["weathercode"],
        "condition": _convertCode(w["weathercode"])
      };
    } catch (_) {
      return null;
    }
  }

  String _convertCode(int code) {
    if (code == 0) return "Clear";
    if (code <= 3) return "Cloudy";
    if (code <= 67) return "Rain";
    if (code <= 77) return "Snow";
    if (code <= 99) return "Storm";
    return "Unknown";
  }
}
