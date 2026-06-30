import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';
import 'package:profix/Techincal/Profile/model/ProfileModel.dart';

class TechnicianProfileRemoteDataSource {
  static const String _baseUrl = 'https://profixapi.runasp.net/api/Technician';
  static const String _typesUrl =
      'https://profixapi.runasp.net/api/TechnicanType';

  Future<void> _resolveTechnicianTypeId(String technicianTypeName) async {
    final cached = await TokenStorage.getTechnicianTypeId();
    if (cached != null && cached.isNotEmpty) return;

    try {
      final response = await http.get(Uri.parse(_typesUrl));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final list = body['data'] as List<dynamic>;
        for (final item in list) {
          final name = item['name']?.toString() ?? '';
          if (name.trim().toLowerCase() ==
              technicianTypeName.trim().toLowerCase()) {
            final id = item['id']?.toString() ?? '';
            await TokenStorage.saveTechnicianTypeId(id);
            print(
              '[ProfileDataSource] technicianTypeId resolved: $id for "$name"',
            );
            return;
          }
        }
        print(
          '[ProfileDataSource] WARNING: No matching type found for "$technicianTypeName"',
        );
      }
    } catch (e) {
      print('[ProfileDataSource] Could not resolve technicianTypeId: $e');
    }
  }

  Future<TechnicianProfileModel> getProfile() async {
    final token = await TokenStorage.getToken();

    final response = await http.get(
      Uri.parse('$_baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('[ProfileDataSource] GET profile → ${response.statusCode}');
    print('[ProfileDataSource] Body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body['data'] as Map<String, dynamic>;
      final profile = TechnicianProfileModel.fromJson(data);

      await TokenStorage.saveUserId(profile.userId);

      await _resolveTechnicianTypeId(profile.technicianTypeName);

      return profile;
    } else {
      throw Exception('Failed to load profile: ${response.statusCode}');
    }
  }

  MediaType _imageMediaType(File file) {
    final ext = file.path.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'heic':
      case 'heif':
        return MediaType('image', 'heic');
      case 'jpg':
      case 'jpeg':
      default:
        return MediaType('image', 'jpeg');
    }
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phoneNumber,
    required String email,
    required String city,
    required String technicianTypeId,
    double? latitude,
    double? longitude,
    File? profileImage,
  }) async {
    final token = await TokenStorage.getToken();

    final uri = Uri.parse('$_baseUrl/Update/$userId');
    final request = http.MultipartRequest('PUT', uri);

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['FullName'] = fullName;
    request.fields['PhoneNumber'] = phoneNumber;
    request.fields['Email'] = email;
    request.fields['City'] = city;
    request.fields['TechnicianTypeId'] = technicianTypeId;
    if (latitude != null) request.fields['Latitude'] = latitude.toString();
    if (longitude != null) request.fields['Longitude'] = longitude.toString();

    if (profileImage != null) {
      print('[ProfileDataSource] Uploading image: ${profileImage.path}');
      request.files.add(
        await http.MultipartFile.fromPath(
          'ProfileImage',
          profileImage.path,
          contentType: _imageMediaType(profileImage),
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    print('[ProfileDataSource] PUT update → ${response.statusCode}');
    print('[ProfileDataSource] Body: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to update profile: ${response.statusCode}');
    }
  }

  Future<void> deleteProfile(String userId) async {
    final token = await TokenStorage.getToken();

    final response = await http.delete(
      Uri.parse('$_baseUrl/Delete/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print('[ProfileDataSource] GET profile → ${response.statusCode}');
    print('[ProfileDataSource] Body: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete profile: ${response.statusCode}');
    }
  }
}
