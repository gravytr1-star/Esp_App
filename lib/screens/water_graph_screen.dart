import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../services/history_service.dart';
import '../services/ble_service.dart';

class WaterGraphScreen extends StatefulWidget {
  const WaterGraphScreen({super.key});

  @override
  State<WaterGraphScreen> createState() => _WaterGraphScreenState();
}

class _WaterGraphScreenState extends State<WaterGraphScreen> {
  List<double> data = [];
  int liveLevel = 0;

  @override
  void initState() {
    super.initState();
    _load();
    BLEService.instance.waterLevelStream.listen((v) {
      setState(() {
        liveLevel = v;
      });
      // push to history (sample)
      HistoryService.instance.pushLevel(v.toDouble());
      _load(); // refresh the small graph after push
    });
  }

  Future<void> _load() async {
    final h = await HistoryService.instance.getHistorySimple(max: 60);
    setState(() => data = h);
  }

  LineChartData _buildChartData() {
    final spots = <FlSpot>[];
    for (int i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[i]));
    }
    final minY = 0.0;
    final maxY = 100.0;

    return LineChartData(
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
      minX: data.isEmpty ? 0 : 0,
      maxX: data.isEmpty ? 1 : (data.length - 1).toDouble(),
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: Colors.cyan,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: Colors.cyan.withOpacity(0.12)),
          barWidth: 3,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Water History")),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text("Live level"),
                subtitle: Text("$liveLevel%"),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _load,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: data.isEmpty
                  ? const Center(child: Text("No history yet — connect ESP32 and wait"))
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: LineChart(_buildChartData()),
                    ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await HistoryService.instance.clearHistory();
                _load();
              },
              child: const Text("Clear history"),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
