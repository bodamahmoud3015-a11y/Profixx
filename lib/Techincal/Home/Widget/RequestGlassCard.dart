import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Techincal/Home/Service/ServiceRequestApiTechical.dart';
import 'package:profix/Techincal/Home/Widget/GlassContainer.dart';
import 'package:profix/Techincal/Home/models/ServiceRequestModelTechical.dart'
    show RequestStatus, ServiceRequestModel;

class RequestGlassCard extends StatefulWidget {
  final ServiceRequestModel request;
  final VoidCallback? onAccept;
  final VoidCallback? onComplete;
  final int index;

  const RequestGlassCard({
    super.key,
    required this.request,
    this.onAccept,
    this.onComplete,
    this.index = 0,
  });

  @override
  State<RequestGlassCard> createState() => _RequestGlassCardState();
}

class _RequestGlassCardState extends State<RequestGlassCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  bool _revealed = false;
  bool _dispatching = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fade = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
        );

    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  ({String label, Color color, IconData iconData}) get _statusInfo {
    switch (widget.request.status) {
      case RequestStatus.noTechnicianAvailable:
        return (
          label: 'New',
          color: const Color(0xFF5B5B5B),
          iconData: Icons.schedule,
        );
      case RequestStatus.assigned:
      case RequestStatus.inProgress:
        return (
          label: 'In progress',
          color: const Color(0xFF0B3D91),
          iconData: Icons.build,
        );
      case RequestStatus.completed:
        return (
          label: 'Done',
          color: const Color(0xFF1F6FE0),
          iconData: Icons.check_circle,
        );
      case RequestStatus.rejected:
        return (
          label: 'Rejected',
          color: const Color(0xFFB00020),
          iconData: Icons.close,
        );
      default:
        return (
          label: widget.request.status,
          color: Colors.grey,
          iconData: Icons.info_outline,
        );
    }
  }

  void _handleActionTap(VoidCallback? realAction) {
    if (_dispatching || realAction == null) return;
    setState(() {
      _revealed = true;
      _dispatching = true;
    });
    Future.delayed(const Duration(milliseconds: 7500), () {
      if (mounted) realAction();
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo;
    final imgUrl = ServiceRequestApi.imageUrl(widget.request.image);
    final request = widget.request;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GlassContainer(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imgUrl != null
                        ? Image.network(
                            imgUrl,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _fallbackIcon(),
                          )
                        : _fallbackIcon(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Priority: ${request.priority}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.black.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassPill(
                    selected: true,
                    accentColor: status.color,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(status.iconData, size: 14, color: status.color),
                        const SizedBox(width: 6),
                        Text(
                          status.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: status.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                request.description,
                style: const TextStyle(
                  fontSize: 16.5,
                  color: Color(0xFF1A1A1A),
                ),
              ),

              if (request.scheduledDate != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      request.scheduledDate!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],

              _buildCustomerReveal(request),

              const SizedBox(height: 22),

              _buildActions(context, status.label),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerReveal(ServiceRequestModel request) {
    final hasInfo =
        (request.customerName?.isNotEmpty ?? false) ||
        (request.customerPhone?.isNotEmpty ?? false);

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: (!_revealed || !hasInfo)
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0, 1),
                    child: Transform.scale(
                      scale: 0.9 + (0.1 * value.clamp(0, 1)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F8A3D).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF1F8A3D).withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(0xFF1F8A3D),
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request.customerName?.isNotEmpty == true
                                  ? request.customerName!
                                  : 'Customer',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              request.customerPhone?.isNotEmpty == true
                                  ? request.customerPhone!
                                  : '-',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.phone, color: Color(0xFF1F8A3D)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _fallbackIcon() => Container(
    width: 48,
    height: 48,
    color: Colors.white.withOpacity(0.4),
    child: const Icon(Icons.build, color: Color(0xFF0B3D91)),
  );

  Widget _buildActions(BuildContext context, String statusLabel) {
    if (widget.request.status == RequestStatus.noTechnicianAvailable) {
      return _ActionButton(
        label: 'Complete',
        color: Colors.grey,
        fullWidth: true,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('مفيش تكنيكال متعين على الطلب ده'),
              backgroundColor: Color(0xFFB00020),
            ),
          );
        },
      );
    }

    if (statusLabel == 'New') {
      return _ActionButton(
        label: 'Complete',
        color: const Color(0xFF1F8A3D),
        fullWidth: true,
        onTap: () => _handleActionTap(widget.onAccept),
      );
    }
    if (statusLabel == 'In progress') {
      return _ActionButton(
        label: 'Complete',
        color: const Color(0xFF1F8A3D),
        fullWidth: true,
        onTap: () => _handleActionTap(widget.onComplete),
      );
    }
    return const SizedBox.shrink();
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool outlined;
  final bool fullWidth;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    // ignore: unused_element_parameter
    this.outlined = false,
    this.fullWidth = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final button = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: color.withOpacity(outlined ? 0.12 : 0.28),
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.8), width: 1.4),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
