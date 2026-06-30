import 'package:flutter/material.dart';

class BottomCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - 60);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 60,
      0,
      size.height - 60,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(BottomCircleClipper oldClipper) => false;
}
