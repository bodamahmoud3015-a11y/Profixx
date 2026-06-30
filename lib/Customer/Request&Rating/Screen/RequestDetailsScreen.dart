import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Request&Rating/Widget/GlassBackground.dart';
import 'package:profix/Customer/Request&Rating/Widget/StatusBadge.dart';

import '../Models/ServiceRequestModel & Rating.dart';
import '../Services/ServiceRequestApi & Rating.dart';

class RequestDetailsScreen extends StatefulWidget {
  final String requestId;

  const RequestDetailsScreen({super.key, required this.requestId});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  ServiceRequestModel? _request;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ServiceRequestApi.getRequestDetail(widget.requestId);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success) {
        _request = result.data;
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  ({String label, Color color, IconData icon, bool filled}) _statusInfo(
    ServiceRequestModel r,
  ) {
    switch (r.normalizedStatus) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF1F2937),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Request Details',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off, size: 48, color: Colors.grey.shade500),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchDetails,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    final request = _request;
    if (request == null) {
      return const SizedBox.shrink();
    }

    final status = _statusInfo(request);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade200,
                      child: request.hasImage
                          ? Image.network(
                              request.fullImageUrl(
                                    'https://profixapi.runasp.net',
                                  ) ??
                                  '',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.build_circle,
                                color: Colors.grey.shade500,
                              ),
                            )
                          : Icon(
                              Icons.build_circle,
                              color: Colors.grey.shade500,
                              size: 28,
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.title,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    status: status.label,
                    color: status.color,
                    icon: status.icon,
                    filled: status.filled,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                request.description,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  _metaItem(
                    Icons.location_on_outlined,
                    '123 Main street, Apt 4B',
                  ),
                  if (request.scheduledDate != null)
                    _metaItem(
                      Icons.calendar_today_outlined,
                      request.scheduledDate!,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Status Timeline',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 18),
              _timelineStep(
                icon: Icons.access_time,
                label: 'Status Timeline',
                isLast: false,
                active: true,
              ),
              _timelineStep(
                icon: Icons.check_box,
                label: 'Technician Assigned',
                isLast: false,
                active:
                    request.technicianId != null ||
                    request.normalizedStatus != RequestStatus.pending,
              ),
              _timelineStep(
                icon: Icons.star_border,
                label: 'Job Completed',
                isLast: true,
                active: request.normalizedStatus == RequestStatus.completed,
              ),
            ],
          ),
        ),
        if (request.technicianName != null) ...[
          const SizedBox(height: 18),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assigned Technician',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ClipOval(
                      child: Container(
                        width: 52,
                        height: 52,
                        color: Colors.grey.shade200,
                        child: request.technicianImage != null
                            ? Image.network(
                                request.technicianImage!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.person),
                              )
                            : const Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.technicianName!,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (request.technicianRating != null) ...[
                                const Icon(
                                  Icons.star,
                                  size: 16,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  request.technicianRating!.toStringAsFixed(1),
                                ),
                                const SizedBox(width: 14),
                              ],
                              if (request.technicianJobsCount != null) ...[
                                const Icon(
                                  Icons.check_box_outlined,
                                  size: 16,
                                  color: Color(0xFF1E3A8A),
                                ),
                                const SizedBox(width: 4),
                                Text('${request.technicianJobsCount} jobs'),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (request.normalizedStatus == RequestStatus.completed) ...[
          const SizedBox(height: 18),
          if (request.reviewRating != null)
            _reviewSubmittedCard(request)
          else
            _rateNowCard(request),
        ],
      ],
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white.withOpacity(0.3),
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
          child: child,
        ),
      ),
    );
  }

  Widget _metaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF1E3A8A)),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade800),
        ),
      ],
    );
  }

  Widget _timelineStep({
    required IconData icon,
    required String label,
    required bool isLast,
    required bool active,
  }) {
    final color = active ? const Color(0xFF22C55E) : Colors.grey.shade400;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(icon, size: 18, color: Colors.white),
            ),
            if (!isLast)
              Container(width: 2, height: 36, color: color.withOpacity(0.5)),
          ],
        ),
        const SizedBox(width: 14),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF1F2937) : Colors.grey.shade500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewSubmittedCard(ServiceRequestModel request) {
    final rating = request.reviewRating!.round().clamp(0, 5);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF22C55E).withOpacity(0.18),
        border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.check_box, color: Color(0xFF22C55E)),
              SizedBox(width: 8),
              Text(
                'Review Submitted',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                Icons.star,
                color: i < rating ? Colors.amber : Colors.grey.shade300,
                size: 26,
              ),
            ),
          ),
          if (request.reviewComment != null &&
              request.reviewComment!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '"${request.reviewComment}"',
              style: const TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _rateNowCard(ServiceRequestModel request) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'قيّم الفني',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _showRatingSheet(request),
            child: const Text('إضافة تقييم'),
          ),
        ],
      ),
    );
  }

  void _showRatingSheet(ServiceRequestModel request) {
    double selectedRating = 5;
    final commentController = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'قيّم الخدمة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starValue = i + 1;
                      return IconButton(
                        icon: Icon(
                          starValue <= selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () {
                          setSheetState(() {
                            selectedRating = starValue.toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'اكتب تعليقك (اختياري)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              setSheetState(() => isSubmitting = true);

                              final result =
                                  await ServiceRequestApi.submitRating(
                                    serviceRequestId: request.id,
                                    ratingValue: selectedRating,
                                    comment: commentController.text.trim(),
                                  );

                              if (!sheetContext.mounted) return;

                              if (result.success) {
                                Navigator.of(sheetContext).pop();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم إرسال التقييم بنجاح'),
                                    ),
                                  );
                                  _fetchDetails();
                                }
                              } else {
                                setSheetState(() => isSubmitting = false);
                                ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      result.errorMessage ??
                                          'حصل خطأ، حاول تاني',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('إرسال التقييم'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
