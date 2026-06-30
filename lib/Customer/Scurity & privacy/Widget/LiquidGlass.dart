import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Widget/Palette.dart'
    show Palette;

class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool tinted;
  final double blurSigma;
  final double baseOpacity;

  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.width,
    this.height,
    this.tinted = false,
    this.blurSigma = 32,
    this.baseOpacity = 0.66,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: tinted ? 18 : blurSigma,
          sigmaY: tinted ? 18 : blurSigma,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: tinted
                  ? [
                      Palette.selectedGradientTop.withOpacity(0.92),
                      Palette.selectedGradientBottom.withOpacity(0.92),
                    ]
                  : [
                      Colors.white.withOpacity(baseOpacity),
                      Colors.white.withOpacity(baseOpacity - 0.10),
                    ],
            ),
            border: Border.all(
              color: tinted
                  ? const Color(0xFF93B0EA).withOpacity(0.55)
                  : Colors.white.withOpacity(0.85),
              width: 1.0,
            ),
            boxShadow: tinted
                ? [
                    BoxShadow(
                      color: Palette.selectedGradientBottom.withOpacity(0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.45),
                      blurRadius: 1,
                      spreadRadius: -1,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.55),
                      blurRadius: 1,
                      spreadRadius: -1,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: child,
        ),
      ),
    );
  }
}
