import 'dart:io';

class RegisterRequestTechincal {
  final String userName;
  final String email;
  final String password;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final String technicianTypeId;
  final File? profileImage;

  RegisterRequestTechincal({
    required this.userName,
    required this.email,
    required this.password,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.technicianTypeId,
    this.profileImage,
  });

  Map<String, String> toFields() => {
    'UserName': userName,
    'Email': email,
    'Password': password,
    'FullName': fullName,
    'PhoneNumber': phoneNumber,
    'Address': address,
    'City': city,
    'Country': country,
    'Latitude': latitude.toString(),
    'Longitude': longitude.toString(),
    'TechnicianTypeId': technicianTypeId,
  };
}

class RegisterResponseTechincal {
  final int status;
  final String message;
  final dynamic data;

  RegisterResponseTechincal({
    required this.status,
    required this.message,
    this.data,
  });

  factory RegisterResponseTechincal.fromJson(Map<String, dynamic> json) =>
      RegisterResponseTechincal(
        status: json['status'] ?? 0,
        message: json['message'] ?? '',
        data: json['data'],
      );

  bool get isSuccess => status == 200 || status == 201;
}
