import 'package:flutter/material.dart';

import '../../../Customer/Home/Widget/LocationPinPainter.dart';

class CenterPin extends StatelessWidget {
  const CenterPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size(42, 54), painter: LocationPinPainter()),
        Container(
          width: 14,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.18),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }
}
