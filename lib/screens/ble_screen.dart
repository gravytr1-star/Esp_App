import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/ble_service.dart';

class BleScreen extends StatefulWidget {
  const BleScreen({super.key});

  @override
  State<BleScreen> createState() => _BleScreenState();
}

class _BleScreenState extends State<BleScreen> {
  bool scanning = false;
  List<BluetoothDevice> devices = [];

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  void _startScan() async {
    setState(() => scanning = true);
    devices = await BLEService.instance.scanForDevices();
    setState(() => scanning = false);
  }

  void _connect(BluetoothDevice d) async {
    await BLEService.instance.connect(d);
    if (mounted) Navigator.pop(context); // return to HomeScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bluetooth Devices"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (scanning)
            const LinearProgressIndicator(),

          Expanded(
            child: devices.isEmpty
                ? const Center(
                    child: Text("No ESP32 devices found"),
                  )
                : ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, i) {
                      return ListTile(
                        title: Text(devices[i].name),
                        subtitle: Text(devices[i].id.toString()),
                        trailing: const Icon(Icons.bluetooth),
                        onTap: () => _connect(devices[i]),
                      );
                    },
                  ),
          ),

          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _startScan,
            child: const Text("Scan Again"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
