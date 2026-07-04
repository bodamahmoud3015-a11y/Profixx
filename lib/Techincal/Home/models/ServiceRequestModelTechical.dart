class ServiceRequestModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final String? technicianId;
  final String? technicianName;
  final String? technicianPhone;
  final String image;
  final String priority;
  final String? customerName;
  final String? customerPhone;
  final String? scheduledDate;

  ServiceRequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.technicianId,
    this.technicianName,
    this.technicianPhone,
    required this.image,
    required this.priority,
    this.customerName,
    this.customerPhone,
    this.scheduledDate,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status']?.toString() ?? '',
      technicianId: json['technicianId'],
      technicianName: json['technicanName'] ?? json['technicianName'],
      technicianPhone: json['technicanPhone'] ?? json['technicianPhone'],
      image: json['image'] ?? '',
      priority: json['priority'] ?? '',
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      scheduledDate: json['scheduledDate'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status,
    'technicianId': technicianId,
    'technicanName': technicianName,
    'technicanPhone': technicianPhone,
    'image': image,
    'priority': priority,
    'customerName': customerName,
    'customerPhone': customerPhone,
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