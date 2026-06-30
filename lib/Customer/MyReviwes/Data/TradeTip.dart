import 'package:flutter/material.dart';

class TradeTip {
  final String emoji;
  final String trade;
  final String subtitle;
  final Color accentColor;
  final List<Tip> tips;

  const TradeTip({
    required this.emoji,
    required this.trade,
    required this.subtitle,
    required this.accentColor,
    required this.tips,
  });
}

class Tip {
  final IconData icon;
  final String title;
  final String body;

  const Tip({required this.icon, required this.title, required this.body});
}
