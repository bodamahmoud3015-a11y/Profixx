import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Profile/Widget/GlassContainer.dart';

const Color kPrimary = Color(0xFF007AFF);
const Color kPrimaryDeep = Color(0xFF0051D4);
const Color kAccent = Color(0xFFFF9500);
const Color kSuccess = Color(0xFF34C759);
const Color kDanger = Color(0xFFFF3B30);

const Color kBgTop = Color(0xFFF4F6FB);
const Color kBgBottom = Color(0xFFE9EEF7);

const Color kCardBg = Color(0xA6FFFFFF);
const Color kCardBgDim = Color(0x99FFFFFF);
const Color kDivider = Color(0x1F000000);
const Color kGlassBorder = Color(0xD9FFFFFF);

const Color kTextPrimary = Color(0xFF1C1C1E);
const Color kTextSecondary = Color(0xFF636366);
const Color kTextFaint = Color(0xFFAEAEB2);

class ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? iconColor;

  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (iconColor ?? kPrimary).withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor ?? kPrimary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: kTextFaint,
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 0.5, color: kDivider)),
        ],
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? iconColor;

  const NotificationTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (iconColor ?? kPrimary).withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor ?? kPrimary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: kPrimary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: kTextFaint.withOpacity(0.35),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}
