class ProfileModelCustomer {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profileImage;
  final String? address;
  final String? city;
  final String? country;
  final double? latitude;
  final double? longitude;

  ProfileModelCustomer({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profileImage,
    this.address,
    this.city,
    this.country,
    this.latitude,
    this.longitude,
  });

  factory ProfileModelCustomer.fromJson(Map<String, dynamic> json) {
    return ProfileModelCustomer(
      userId: json['userId'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      profileImage: json['profileImage'],
      address: json['address'],
      city: json['city'],
      country: json['country'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (country != null) 'country': country,
    };
  }

  ProfileModelCustomer copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? profileImage,
    String? address,
    String? city,
    String? country,
  }) {
    return ProfileModelCustomer(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
