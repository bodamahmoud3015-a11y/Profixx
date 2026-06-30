class TechnicianTypeModel {
  final String id;
  final String name;

  TechnicianTypeModel({required this.id, required this.name});

  factory TechnicianTypeModel.fromJson(Map<String, dynamic> json) {
    return TechnicianTypeModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  String toString() => 'TechnicianTypeModel(id: $id, name: $name)';
}

class ServiceRequestModel {
  final String Title;
  final String description;
  final String technicianTypeId;
  final double latitude;
  final double longitude;
  final String priority;
  final DateTime scheduledDate;
  final String? imagePath;

  ServiceRequestModel({
    required this.Title,
    required this.description,
    required this.technicianTypeId,
    required this.latitude,
    required this.longitude,
    required this.priority,
    required this.scheduledDate,
    this.imagePath,
  });

  String get _formattedDate {
    final dt = scheduledDate.toUtc();
    return '${dt.toIso8601String().substring(0, 23)}Z';
  }

  String get _formattedPriority =>
      priority[0].toUpperCase() + priority.substring(1).toLowerCase();

  Map<String, String> toFormFields() {
    return {
      'Title': Title,
      'Description': description,
      'TechnicianTypeId': technicianTypeId,
      'Latitude': latitude.toString(),
      'Longitude': longitude.toString(),
      'Priority': _formattedPriority,
      'ScheduledDate': _formattedDate,
    };
  }
}

class ServiceRequestResponseModel {
  final int status;
  final String message;
  final Map<String, dynamic>? data;

  ServiceRequestResponseModel({
    required this.status,
    required this.message,
    this.data,
  });

  factory ServiceRequestResponseModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestResponseModel(
      status: json['status'] is int
          ? json['status']
          : int.tryParse(json['status']?.toString() ?? '') ?? 0,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic> ? json['data'] : null,
    );
  }

  bool get isSuccess => status == 200 || status == 201;
}
