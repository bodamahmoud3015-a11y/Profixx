import 'package:flutter/material.dart';
import 'package:profix/Customer/Home/Widget/LocationPinPainter.dart';
import 'package:profix/File_Public/Location/Widget/PaletteLocation.dart';

class PulsingLocationDot extends StatelessWidget {
  final AnimationController controller;
  const PulsingLocationDot({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        final scale = 1.0 + (t * 1.8);
        final opacity = (1.0 - t).clamp(0.0, 1.0);

        return SizedBox(
          width: 90,
          height: 110,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Palette.signal.withOpacity(opacity * 0.35),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -9,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.55),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -17,
                child: CustomPaint(
                  size: const Size(40, 50),
                  painter: LocationPinPainter(),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'You',
                    style: TextStyle(
                      color: Palette.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
