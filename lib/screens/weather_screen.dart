import 'package:flutter/material.dart';
import '../services/location_weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Map<String, dynamic>? weather;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  Future<void> loadWeather() async {
    final w = await LocationWeatherService.instance.getWeather();
    setState(() {
      weather = w;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(body: Center(child: CircularProgressIndicator()));

    if (weather == null) {
      return Scaffold(
          appBar: AppBar(title: const Text("Weather")),
          body: const Center(child: Text("Error loading weather")));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Weather")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${weather!['temperature']} °C",
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            Text("Condition: ${weather!['condition']}",
                style: const TextStyle(fontSize: 22)),
            Text("Wind: ${weather!['windspeed']} km/h"),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: loadWeather, child: const Text("Refresh"))
          ],
        ),
      ),
    );
  }
}
