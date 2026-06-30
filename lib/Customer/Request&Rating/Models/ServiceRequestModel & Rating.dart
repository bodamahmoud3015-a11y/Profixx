class ServiceRequestModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final String? technicianId;
  final String image;
  final String priority;
  final String? scheduledDate;

  final String? technicianName;
  final String? technicianImage;
  final double? technicianRating;
  final int? technicianJobsCount;
  final double? reviewRating;
  final String? reviewComment;

  ServiceRequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.technicianId,
    required this.image,
    required this.priority,
    required this.scheduledDate,
    this.technicianName,
    this.technicianImage,
    this.technicianRating,
    this.technicianJobsCount,
    this.reviewRating,
    this.reviewComment,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'NoTechnicianAvailable',
      technicianId: json['technicianId']?.toString(),
      image: json['image']?.toString() ?? '',
      priority: (json['priority']?.toString() ?? 'Normal'),
      scheduledDate: json['scheduledDate']?.toString(),
      technicianName:
          json['technicianName']?.toString() ??
          json['technician']?['name']?.toString(),
      technicianImage:
          json['technicianImage']?.toString() ??
          json['technician']?['image']?.toString(),
      technicianRating: _toDouble(
        json['technicianRating'] ?? json['technician']?['rating'],
      ),
      technicianJobsCount: _toInt(
        json['technicianJobsCount'] ?? json['technician']?['jobsCount'],
      ),
      reviewRating: _toDouble(json['reviewRating'] ?? json['ratingValue']),
      reviewComment:
          json['reviewComment']?.toString() ?? json['comment']?.toString(),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  bool get hasImage => image.trim().isNotEmpty;

  String? fullImageUrl(String baseUrl) {
    if (!hasImage) return null;
    if (image.startsWith('http')) return image;
    return '$baseUrl$image';
  }

  RequestStatus get normalizedStatus {
    switch (status) {
      case 'Completed':
      case 'COMPLETED':
        return RequestStatus.completed;
      case 'InProgress':
      case 'IN_PROGRESS':
        return RequestStatus.inProgress;
      case 'Pending':
      case 'PENDING':
        return RequestStatus.pending;
      case 'NoTechnicianAvailable':
      default:
        return RequestStatus.pending;
    }
  }
}

enum RequestStatus { pending, inProgress, completed }

class RatingRequestModel {
  final String serviceRequestId;
  final double ratingValue;
  final String comment;

  RatingRequestModel({
    required this.serviceRequestId,
    required this.ratingValue,
    required this.comment,
  });

  Map<String, dynamic> toJson() => {
    'serviceRequestId': serviceRequestId,
    'ratingValue': ratingValue,
    'comment': comment,
  };
}
