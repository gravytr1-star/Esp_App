import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_weather_service.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lat = LocationWeatherService.instance.lat ?? 0.0;
    final lon = LocationWeatherService.instance.lon ?? 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text("Live Map")),
      body: FlutterMap(
        options: MapOptions(
          center: LatLng(lat, lon),
          zoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: 'water-monitor-app',
          )
        ],
      ),
    );
  }
}
