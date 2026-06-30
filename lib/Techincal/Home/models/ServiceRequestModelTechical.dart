class ServiceRequestModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final String? technicianId;
  final String image;
  final String priority;
  final String? scheduledDate;

  ServiceRequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.technicianId,
    required this.image,
    required this.priority,
    this.scheduledDate,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status']?.toString() ?? '',
      technicianId: json['technicianId'],
      image: json['image'] ?? '',
      priority: json['priority'] ?? '',
      scheduledDate: json['scheduledDate'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status,
    'technicianId': technicianId,
    'image': image,
    'priority': priority,
    'scheduledDate': scheduledDate,
  };
}

class RequestStatus {
  static const noTechnicianAvailable = 'NoTechnicianAvailable';
  static const assigned = 'Assigned';
  static const completed = 'Completed';
  static const rejected = 'Rejected';
  static const inProgress = 'InProgress';
}
