import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Request&Rating/Widget/StatusBadge.dart';

import '../Models/ServiceRequestModel & Rating.dart';

class GlassRequestCard extends StatelessWidget {
  final ServiceRequestModel request;
  final VoidCallback onTap;
  final VoidCallback? onChatTap;

  const GlassRequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.onChatTap,
  });

  ({String label, Color color, IconData icon, bool filled}) get _statusInfo {
    switch (request.normalizedStatus) {
      case RequestStatus.completed:
        return (
          label: 'Completed',
          color: const Color(0xFF22C55E),
          icon: Icons.check_box,
          filled: true,
        );
      case RequestStatus.inProgress:
        return (
          label: 'In progress',
          color: const Color(0xFF3B82F6),
          icon: Icons.build,
          filled: false,
        );
      case RequestStatus.pending:
        return (
          label: 'Pending',
          color: const Color(0xFF6B7280),
          icon: Icons.access_time,
          filled: false,
        );
    }
  }

  IconData get _serviceEmojiIcon {
    final t = request.title.toLowerCase();
    if (t.contains('سباك') || t.contains('تسريب') || t.contains('plumb')) {
      return Icons.plumbing;
    }
    if (t.contains('كهرب') || t.contains('electric')) {
      return Icons.lightbulb;
    }
    if (t.contains('نجار') || t.contains('carpenter')) {
      return Icons.handyman;
    }
    return Icons.build_circle;
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white.withOpacity(0.22),
              border: Border.all(
                color: const Color(0xFF1E3A8A).withOpacity(0.45),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvatar(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2937),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            request.description,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.grey.shade700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      status: status.label,
                      color: status.color,
                      icon: status.icon,
                      filled: status.filled,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildMetaRow(),
                if (request.normalizedStatus == RequestStatus.inProgress) ...[
                  const SizedBox(height: 14),
                  _buildChatRow(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final hasImage = request.hasImage;
    return Stack(
      children: [
        ClipOval(
          child: Container(
            width: 56,
            height: 56,
            color: Colors.grey.shade200,
            child: hasImage
                ? Image.network(
                    request.fullImageUrl('https://profixapi.runasp.net') ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      _serviceEmojiIcon,
                      color: Colors.grey.shade500,
                      size: 26,
                    ),
                  )
                : Icon(
                    _serviceEmojiIcon,
                    color: Colors.grey.shade500,
                    size: 26,
                  ),
          ),
        ),
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4),
              ],
            ),
            child: Icon(
              _serviceEmojiIcon,
              size: 14,
              color: Colors.amber.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaRow() {
    return Wrap(
      spacing: 18,
      runSpacing: 8,
      children: [
        _metaItem(Icons.location_on_outlined, '123 Main street, Apt 4B'),
        if (request.scheduledDate != null)
          _metaItem(Icons.calendar_today_outlined, request.scheduledDate!),
      ],
    );
  }

  Widget _metaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF1E3A8A)),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 13, color: Colors.grey.shade800)),
      ],
    );
  }

  Widget _buildChatRow() {
    return GestureDetector(
      onTap: onChatTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.chat_bubble_outline,
            size: 18,
            color: Color(0xFF1E3A8A),
          ),
          const SizedBox(width: 8),
          const Text(
            'Chat with the Technical',
            style: TextStyle(
              color: Color(0xFF1E3A8A),
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 18, color: Color(0xFF1E3A8A)),
        ],
      ),
    );
  }
}
