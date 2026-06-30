import 'package:flutter/material.dart';

class Clause {
  final IconData icon;
  final String title;
  final Color color;
  final List<String> paragraphs;

  const Clause({
    required this.icon,
    required this.title,
    required this.color,
    required this.paragraphs,
  });
}
