import 'package:flutter/material.dart';
import 'dart:math';

class CustomLoader extends StatefulWidget {
  final double size;
  const CustomLoader({super.key, this.size = 40.0});

  @override
  State<CustomLoader> createState() => _CustomLoaderState();
}

// SingleTickerProviderStateMixin is required to run the animation smoothly
class _CustomLoaderState extends State<CustomLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // This tells the loader to rotate continuously, completing a full spin every 1 second
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose(); // Prevent memory leaks when the loader is hidden
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _GradientArcPainter(),
        ),
      ),
    );
  }
}

class _GradientArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final paint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0x0000E5FF), // 0%: Transparent Cyan
          Color(0xFF00E5FF), // 75%: Solid Cyan (End of the visible arc)
          Color(
              0x0000E5FF), // 100%: Transparent padding to hide the stroke cap dot
        ],
        stops: [0.0, 0.75, 1.0], // Aligns exactly with the 270-degree arc
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Draw the arc covering exactly 75% of the circle (3 * pi / 2 radians)
    canvas.drawArc(rect, 0.0, 3 * pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
