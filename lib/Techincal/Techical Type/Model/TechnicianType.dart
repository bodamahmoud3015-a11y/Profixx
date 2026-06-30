class TechnicianType {
  final String id;
  final String name;

  TechnicianType({required this.id, required this.name});

  factory TechnicianType.fromJson(Map<String, dynamic> json) =>
      TechnicianType(id: json['id'] as String, name: json['name'] as String);
}

class TechnicianTypeListResponse {
  final int status;
  final String message;
  final List<TechnicianType> data;

  TechnicianTypeListResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory TechnicianTypeListResponse.fromJson(Map<String, dynamic> json) =>
      TechnicianTypeListResponse(
        status: json['status'] ?? 0,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>)
            .map((e) => TechnicianType.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
