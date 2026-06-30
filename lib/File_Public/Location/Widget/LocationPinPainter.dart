import 'package:flutter/material.dart';
import 'package:profix/File_Public/Location/Widget/PaletteLocation.dart';

class LocationPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, w / 2);
    final radius = w / 2;

    final path = Path();
    path.addOval(Rect.fromCircle(center: center, radius: radius));

    final tailPath = Path()
      ..moveTo(center.dx - radius * 0.62, center.dy + radius * 0.62)
      ..quadraticBezierTo(
        center.dx,
        h,
        center.dx + radius * 0.62,
        center.dy + radius * 0.62,
      )
      ..close();

    final combined = Path.combine(PathOperation.union, path, tailPath);

    canvas.drawShadow(combined, Colors.black.withOpacity(0.30), 4, false);

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Palette.signal, Palette.signalDeep],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(combined, fillPaint);

    canvas.drawCircle(
      center,
      radius * 0.42,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius * 0.20,
      Paint()
        ..color = Palette.signal
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
