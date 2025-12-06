import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'history_service.dart';

class BLEService {
  BLEService._();
  static final BLEService instance = BLEService._();

  BluetoothDevice? _device;
  BluetoothCharacteristic? _waterLevelChar;

  final StreamController<int> _levelStream = StreamController<int>.broadcast();
  Stream<int> get waterLevelStream => _levelStream.stream;

  // UUIDs must match the ESP32 code
  static const String SERVICE_UUID = "12345678-1234-5678-1234-56789abcdef0";
  static const String CHARACTERISTIC_UUID = "abcdef01-1234-5678-1234-56789abcdef0";

  // -----------------------------
  // SCAN
  // -----------------------------
  Future<List<BluetoothDevice>> scanForDevices() async {
    final flutterBlue = FlutterBluePlus.instance;
    List<BluetoothDevice> found = [];

    await flutterBlue.startScan(timeout: const Duration(seconds: 4));

    flutterBlue.scanResults.listen((results) {
      for (var r in results) {
        if (r.device.name.isNotEmpty && !found.contains(r.device)) {
          found.add(r.device);
        }
      }
    });

    await Future.delayed(const Duration(seconds: 4));
    flutterBlue.stopScan();

    return found;
  }

  // -----------------------------
  // CONNECT
  // -----------------------------
  Future<bool> connect(BluetoothDevice device) async {
    try {
      _device = device;
      await _device!.connect(autoConnect: false);
      return await _discoverServices();
    } catch (e) {
      return false;
    }
  }

  // -----------------------------
  // DISCOVER SERVICES + CHARACTERISTIC
  // -----------------------------
  Future<bool> _discoverServices() async {
    if (_device == null) return false;

    final services = await _device!.discoverServices();
    for (var s in services) {
      if (s.uuid.toString().toLowerCase() == SERVICE_UUID.toLowerCase()) {
        for (var c in s.characteristics) {
          if (c.uuid.toString().toLowerCase() ==
              CHARACTERISTIC_UUID.toLowerCase()) {
            _waterLevelChar = c;

            // enable notifications
            await c.setNotifyValue(true);

            c.value.listen((data) {
              if (data.isNotEmpty) {
                int lvl = data[0];
                _levelStream.add(lvl);
                HistoryService.instance.pushLevel(lvl.toDouble());
              }
            });

            return true;
          }
        }
      }
    }

    return false;
  }

  // -----------------------------
  // READ WATER LEVEL
  // -----------------------------
  Future<int> readWaterLevel() async {
    try {
      if (_waterLevelChar == null) return waterLevelStream.last == null ? 0 : 0;

      final data = await _waterLevelChar!.read();
      if (data.isEmpty) return 0;
      return data[0];
    } catch (_) {
      return 0;
    }
  }

  // -----------------------------
  // DISCONNECT
  // -----------------------------
  Future<void> disconnect() async {
    try {
      await _device?.disconnect();
    } catch (_) {}

    _device = null;
    _waterLevelChar = null;
  }
}
