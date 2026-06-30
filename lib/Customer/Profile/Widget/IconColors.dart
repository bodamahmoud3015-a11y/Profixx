import 'package:flutter/material.dart';
import 'package:profix/Customer/Profile/Widget/ProfileMenuTile.dart';

class IconColors {
  static const Color orange = Color(0xFFFF9500);
  static const Color purple = Color(0xFFAF52DE);
  static const Color green = Color(0xFF34C759);
  static const Color cyan = Color(0xFF32ADE6);
  static const Color amber = Color(0xFFFFCC00);
  static const Color teal = Color(0xFF30B0C7);
  static const Color indigo = Color(0xFF5856D6);
  static const Color red = Color(0xFFFF3B30);
}

class GlassBackgrounds {
  static BoxDecoration get lightGradient {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [kBgTop, kBgBottom],
      ),
    );
  }

  static BoxDecoration glassCard() {
    return BoxDecoration(
      color: kCardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static Widget glowOrb(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
        ),
      ),
    );
  }
}
