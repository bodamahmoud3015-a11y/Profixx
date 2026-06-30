class TechnicianProfileModel {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profileImage;
  final String city;
  final String status;
  final double? latitude;
  final double? longitude;
  final String technicianTypeName;
  final double averageRating;

  TechnicianProfileModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profileImage,
    required this.city,
    required this.status,
    this.latitude,
    this.longitude,
    required this.technicianTypeName,
    required this.averageRating,
  });

  factory TechnicianProfileModel.fromJson(Map<String, dynamic> json) {
    return TechnicianProfileModel(
      userId: json['userId'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      profileImage: _fullImageUrl(json['profileImage']),
      city: json['city'] ?? '',
      status: json['status']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      technicianTypeName: json['technicianTypeName'] ?? '',
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'phoneNumber': phoneNumber,
    'profileImage': profileImage,
    'city': city,
    'status': status,
    'latitude': latitude,
    'longitude': longitude,
    'technicianTypeName': technicianTypeName,
    'averageRating': averageRating,
  };

  static const String _baseDomain = 'https://profixapi.runasp.net';

  static String? _fullImageUrl(dynamic value) {
    if (value == null) return null;
    final path = value.toString();
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return path.startsWith('/') ? '$_baseDomain$path' : '$_baseDomain/$path';
  }
}
