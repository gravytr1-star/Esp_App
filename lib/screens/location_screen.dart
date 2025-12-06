import 'package:flutter/material.dart';
import '../services/location_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  double lat = 0, lon = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final pos = await LocationService.instance.getLocation();
    if (pos != null) {
      lat = pos['lat']!;
      lon = pos['lon']!;
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text("Location")), body: loading ? const Center(child: CircularProgressIndicator()) : FlutterMap(
      options: MapOptions(center: LatLng(lat, lon), zoom: 14),
      children: [
        TileLayer(urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png", userAgentPackageName: 'esp32_water_app'),
        MarkerLayer(markers: [Marker(point: LatLng(lat, lon), width: 80, height: 80, builder: (ctx) => const Icon(Icons.location_on, color: Colors.red, size: 40))])
      ],
    ));
  }
}
