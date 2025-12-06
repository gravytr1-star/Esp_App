import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('hi')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "ESP32 Water Monitor",
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
      ),

      // ⭐ GLOBAL PAGE TRANSITION
      onGenerateRoute: (settings) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) {
            return _resolveRoute(settings);
          },

          // TRANSITION EFFECT
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fade = Tween(begin: 0.0, end: 1.0).animate(animation);
            final slide = Tween(
              begin: const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(animation);

            return FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: slide,
                child: child,
              ),
            );
          },

          transitionDuration: const Duration(milliseconds: 450),
        );
      },
    );
  }

  Widget _resolveRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      default:
        return const HomeScreen();
    }
  }
}
