import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();
  static final PermissionService instance = PermissionService._();

  Future<bool> requestAll() async {
    final loc = await Permission.location.request();
    final scan = await Permission.bluetoothScan.request();
    final conn = await Permission.bluetoothConnect.request();
    final mic = await Permission.microphone.request();

    return loc.isGranted && scan.isGranted && conn.isGranted && mic.isGranted;
  }
}
