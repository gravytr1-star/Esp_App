import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/ble_service.dart';
import '../services/history_service.dart';
import '../services/voice_service.dart';
import '../widgets/animated_blob.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int waterLevel = 0;
  List<double> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();

    // Listen for live BLE updates
    BLEService.instance.waterLevelStream.listen((value) async {
      setState(() => waterLevel = value);

      await HistoryService.instance.pushLevel(value.toDouble());
      _loadHistory();
    });
  }

  Future<void> _loadHistory() async {
    final h = await HistoryService.instance.getHistorySimple(max: 40);
    setState(() => history = h);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔵 Animated blob background
          Positioned(
            top: -120,
            left: -80,
            child: AnimatedBlob(
              size: 380,
              color: Colors.black,
            ),
          ),

          // MAIN CONTENT
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: ListView(
                children: [
                  const SizedBox(height: 10),

                  Text(
                    "ESP32 Water Monitor",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // WATER CARD
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Water Level", style: TextStyle(fontSize: 20)),
                        const SizedBox(height: 12),
                        Text(
                          "$waterLevel%",
                          style: const TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () async {
                            final lvl = await BLEService.instance.readWaterLevel();
                            setState(() => waterLevel = lvl);
                          },
                          child: const Text("Refresh"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // GRAPH CARD
                  _buildGraph(),

                  const SizedBox(height: 25),

                  // NAV BUTTONS
                  _navButton(Icons.bluetooth, "Bluetooth Devices", "/ble"),
                  const SizedBox(height: 12),
                  _navButton(Icons.cloud, "Weather", "/weather"),
                  const SizedBox(height: 12),
                  _navButton(Icons.settings, "Settings", "/settings"),

                  const SizedBox(height: 70),
                ],
              ),
            ),
          ),

          // 🎤 Voice Button
          Positioned(
            bottom: 25,
            right: 25,
            child: FloatingActionButton(
              backgroundColor: Colors.black,
              child: const Icon(Icons.mic, color: Colors.white),
              onPressed: () async {
                final cmd = await VoiceService.instance.listen();
                if (cmd == null) return;

                if (cmd.contains("weather")) Navigator.pushNamed(context, "/weather");
                if (cmd.contains("bluetooth")) Navigator.pushNamed(context, "/ble");
                if (cmd.contains("settings")) Navigator.pushNamed(context, "/settings");
              },
            ),
          ),
        ],
      ),
    );
  }

  // GRAPH UI
  Widget _buildGraph() {
    if (history.isEmpty) {
      return Container(
        height: 160,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.75),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Center(
          child: Text("No water history yet"),
        ),
      );
    }

    final spots = [
      for (int i = 0; i < history.length; i++)
        FlSpot(i.toDouble(), history[i])
    ];

    return Container(
      height: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(22),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          minX: 0,
          maxX: (history.length - 1).toDouble(),
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.cyan,
              barWidth: 3,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.cyan.withOpacity(0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navButton(IconData icon, String title, String route) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.black, size: 26),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
