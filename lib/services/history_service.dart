import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  HistoryService._();
  static final HistoryService instance = HistoryService._();

  static const String _key = "water_history_v1"; // versioned

  Future<void> pushLevel(double value) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    List<dynamic> list = raw == null ? [] : json.decode(raw);
    // Keep timestamped entries: [ [ts, val], ... ]
    list.add([DateTime.now().millisecondsSinceEpoch, value]);
    // keep last 200 points only
    if (list.length > 200) list = list.sublist(list.length - 200);
    await prefs.setString(_key, json.encode(list));
  }

  Future<List<double>> getHistorySimple({int max = 50}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    List<dynamic> list = json.decode(raw);
    // return only values as double (most recent last)
    final vals = list.map<double>((e) => (e[1] as num).toDouble()).toList();
    if (vals.length > max) return vals.sublist(vals.length - max);
    return vals;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
