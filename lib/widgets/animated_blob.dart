import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedBlob extends StatefulWidget {
  final double size;
  final Color color;
  final Duration duration;

  const AnimatedBlob({
    super.key,
    this.size = 300,
    this.color = const Color(0xFF000000),
    this.duration = const Duration(seconds: 6),
  });

  @override
  State<AnimatedBlob> createState() => _AnimatedBlobState();
}

class _AnimatedBlobState extends State<AnimatedBlob>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: widget.duration)..repeat();

    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Path _generateBlob(double t) {
    // Random blob generator using sine curves
    final radius = widget.size / 2;
    final control = radius / 3;
    final p = Path();

    p.moveTo(radius * cos(t), radius * sin(t));
    for (int i = 1; i <= 8; i++) {
      double angle = t + (i * pi / 4);
      p.quadraticBezierTo(
        radius * cos(angle) + Random().nextDouble() * control - control / 2,
        radius * sin(angle) + Random().nextDouble() * control - control / 2,
        radius * cos(angle + pi / 4),
        radius * sin(angle + pi / 4),
      );
    }

    p.close();
    return p;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        return CustomPaint(
          painter: _BlobPainter(
            blobPath: _generateBlob(_anim.value * pi * 2),
            color: widget.color.withOpacity(0.12),
          ),
          size: Size(widget.size, widget.size),
        );
      },
    );
  }
}

class _BlobPainter extends CustomPainter {
  final Path blobPath;
  final Color color;

  _BlobPainter({required this.blobPath, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.drawPath(blobPath.shift(Offset(size.width * 0.1, size.height * 0.1)), paint);
  }

  @override
  bool shouldRepaint(_) => true;
}
