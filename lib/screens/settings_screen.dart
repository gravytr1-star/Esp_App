import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDark = false;
  bool notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // LANGUAGE CARD
          _card(
            title: "Language",
            child: Column(
              children: [
                _langButton("English", Locale('en')),
                _langButton("Hindi", Locale('hi')),
              ],
            ),
          ),

          // THEME TOGGLE
          _card(
            title: "Theme",
            child: SwitchListTile(
              value: isDark,
              title: const Text("Enable Dark Mode"),
              onChanged: (v) {
                setState(() => isDark = v);
                // FUTURE: implement theme change
              },
            ),
          ),

          // NOTIFICATION TOGGLE
          _card(
            title: "Notifications",
            child: SwitchListTile(
              value: notificationsEnabled,
              title: const Text("Water Alerts"),
              onChanged: (v) {
                setState(() => notificationsEnabled = v);
                NotificationService.instance.enabled = v;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _langButton(String text, Locale locale) {
    return ListTile(
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        context.setLocale(locale);
      },
    );
  }
}
