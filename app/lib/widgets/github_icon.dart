import 'package:flutter/material.dart';

class GitHubIcon extends StatelessWidget {
  const GitHubIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);

    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _GitHubPainter(theme.color ?? Colors.black),
    );
  }
}

class _GitHubPainter extends CustomPainter {
  final Color color;

  const _GitHubPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 16)
      ..drawPath(_mark, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GitHubPainter oldDelegate) => oldDelegate.color != color;
}

final Path _mark = Path()
  ..moveTo(8, 0)
  ..cubicTo(3.58, 0, 0, 3.58, 0, 8)
  ..relativeCubicTo(0, 3.54, 2.29, 6.53, 5.47, 7.59)
  ..relativeCubicTo(0.4, 0.07, 0.55, -0.17, 0.55, -0.38)
  ..relativeCubicTo(0, -0.19, -0.01, -0.82, -0.01, -1.49)
  ..relativeCubicTo(-2.01, 0.37, -2.53, -0.49, -2.69, -0.94)
  ..relativeCubicTo(-0.09, -0.23, -0.48, -0.94, -0.82, -1.13)
  ..relativeCubicTo(-0.28, -0.15, -0.68, -0.52, -0.01, -0.53)
  ..relativeCubicTo(0.63, -0.01, 1.08, 0.58, 1.23, 0.82)
  ..relativeCubicTo(0.72, 1.21, 1.87, 0.87, 2.33, 0.66)
  ..relativeCubicTo(0.07, -0.52, 0.28, -0.87, 0.51, -1.07)
  ..relativeCubicTo(-1.78, -0.2, -3.64, -0.89, -3.64, -3.95)
  ..relativeCubicTo(0, -0.87, 0.31, -1.59, 0.82, -2.15)
  ..relativeCubicTo(-0.08, -0.2, -0.36, -1.02, 0.08, -2.12)
  ..relativeCubicTo(0, 0, 0.67, -0.21, 2.2, 0.82)
  ..relativeCubicTo(0.64, -0.18, 1.32, -0.27, 2, -0.27)
  ..relativeCubicTo(0.68, 0, 1.36, 0.09, 2, 0.27)
  ..relativeCubicTo(1.53, -1.04, 2.2, -0.82, 2.2, -0.82)
  ..relativeCubicTo(0.44, 1.1, 0.16, 1.92, 0.08, 2.12)
  ..relativeCubicTo(0.51, 0.56, 0.82, 1.27, 0.82, 2.15)
  ..relativeCubicTo(0, 3.07, -1.87, 3.75, -3.65, 3.95)
  ..relativeCubicTo(0.29, 0.25, 0.54, 0.73, 0.54, 1.48)
  ..relativeCubicTo(0, 1.07, -0.01, 1.93, -0.01, 2.2)
  ..relativeCubicTo(0, 0.21, 0.15, 0.46, 0.55, 0.38)
  ..arcToPoint(
    const Offset(16, 8),
    radius: const Radius.circular(8.013),
    clockwise: false,
  )
  ..cubicTo(16, 3.58, 12.42, 0, 8, 0)
  ..close();
