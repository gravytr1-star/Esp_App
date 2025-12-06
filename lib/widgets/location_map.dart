import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class LocationMap extends StatefulWidget {
  const LocationMap({super.key});

  @override
  State<LocationMap> createState() => _LocationMapState();
}

class _LocationMapState extends State<LocationMap> {
  LatLng? pos;

  @override
  void initState() {
    super.initState();
    Geolocator.getCurrentPosition().then((p) {
      setState(() {
        pos = LatLng(p.latitude, p.longitude);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pos == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return FlutterMap(
      options: MapOptions(center: pos, zoom: 14),
      children: [
        TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
        MarkerLayer(
          markers: [
            Marker(
                point: pos!,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_pin, size: 40, color: Colors.red))
          ],
        )
      ],
    );
  }
}
