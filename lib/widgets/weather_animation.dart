import 'package:flutter/material.dart';

class WeatherAnimation extends StatefulWidget {
  final int weatherCode; // Open-Meteo code
  final double size;
  const WeatherAnimation({super.key, required this.weatherCode, this.size = 140});

  @override
  State<WeatherAnimation> createState() => _WeatherAnimationState();
}

class _WeatherAnimationState extends State<WeatherAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  String _assetForCode(int code) {
    if (code == 0) return 'assets/weather/clear.png';
    if (code <= 3) return 'assets/weather/cloudy.png';
    if (code <= 48) return 'assets/weather/fog.png';
    if (code <= 67) return 'assets/weather/rain.png';
    if (code <= 77) return 'assets/weather/snow.png';
    if (code <= 99) return 'assets/weather/storm.png';
    return 'assets/weather/cloudy.png';
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetForCode(widget.weatherCode);

    // Different simple effects per weather
    if (widget.weatherCode == 0) {
      // sun: breathing scale
      return ScaleTransition(
        scale: Tween(begin: 0.95, end: 1.08).animate(CurvedAnimation(parent: _ctl, curve: Curves.easeInOut)),
        child: Image.asset(asset, width: widget.size, height: widget.size),
      );
    } else if (widget.weatherCode <= 3) {
      // cloudy: slow fade
      return FadeTransition(
        opacity: Tween(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _ctl, curve: Curves.easeInOut)),
        child: Image.asset(asset, width: widget.size, height: widget.size),
      );
    } else if (widget.weatherCode <= 67) {
      // rain: drop animation overlay
      return Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(asset, width: widget.size, height: widget.size),
          Positioned.fill(child: CustomPaint(painter: _RainPainter(anim: _ctl, opacity: 0.6))),
        ],
      );
    } else if (widget.weatherCode <= 77) {
      // snow: gentle vertical float
      return SlideTransition(
        position: Tween(begin: const Offset(0, -0.02), end: const Offset(0, 0.02))
            .animate(CurvedAnimation(parent: _ctl, curve: Curves.easeInOut)),
        child: Image.asset(asset, width: widget.size, height: widget.size),
      );
    } else {
      // storm: quick shake
      return RotationTransition(
        turns: Tween(begin: -0.005, end: 0.005).animate(CurvedAnimation(parent: _ctl, curve: Curves.elasticIn)),
        child: Image.asset(asset, width: widget.size, height: widget.size),
      );
    }
  }
}

class _RainPainter extends CustomPainter {
  final Animation<double> anim;
  final double opacity;
  _RainPainter({required this.anim, this.opacity = 1.0}) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.14 * opacity)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final step = 18.0;
    final offset = anim.value * step;
    for (double x = 0; x < size.width; x += step) {
      final start = Offset(x, (offset + x) % size.height);
      final end = Offset(x + 6, start.dy + 10);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RainPainter oldDelegate) => true;
}
