import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';
import 'package:profix/Techincal/Profile/Screen/ProfileLoading.dart';
import 'package:profix/Techincal/Profile/Service/TechnicianProfileRemoteDataSource.dart';
import 'package:profix/Techincal/Profile/model/ProfileModel.dart';

class TechnicianProfileCubit extends Cubit<TechnicianProfileState> {
  TechnicianProfileCubit() : super(ProfileLoading());

  final TechnicianProfileRemoteDataSource _remoteDataSource =
      TechnicianProfileRemoteDataSource();

  Future<void> fetchProfile() async {
    emit(ProfileLoading());
    try {
      final profile = await _remoteDataSource.getProfile();
      emit(ProfileLoaded(profile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String city,
    double? latitude,
    double? longitude,
    File? profileImage,
  }) async {
    final currentProfile = _currentProfile();
    if (currentProfile == null) return;

    emit(ProfileUpdateLoading(currentProfile));

    try {
      final technicianTypeId = await TokenStorage.getTechnicianTypeId() ?? '';

      await _remoteDataSource.updateProfile(
        userId: currentProfile.userId,
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        city: city,
        technicianTypeId: technicianTypeId,
        latitude: latitude ?? currentProfile.latitude,
        longitude: longitude ?? currentProfile.longitude,
        profileImage: profileImage,
      );

      final updatedProfile = await _remoteDataSource.getProfile();
      emit(ProfileUpdated(updatedProfile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> updateProfileImage(File imageFile) async {
    final currentProfile = _currentProfile();
    if (currentProfile == null) return;

    emit(ProfileUpdateLoading(currentProfile));

    try {
      final technicianTypeId = await TokenStorage.getTechnicianTypeId() ?? '';

      await _remoteDataSource.updateProfile(
        userId: currentProfile.userId,
        fullName: currentProfile.fullName,
        phoneNumber: currentProfile.phoneNumber,
        email: currentProfile.email,
        city: currentProfile.city,
        technicianTypeId: technicianTypeId,
        latitude: currentProfile.latitude,
        longitude: currentProfile.longitude,
        profileImage: imageFile,
      );

      final updatedProfile = await _remoteDataSource.getProfile();
      emit(ProfileUpdated(updatedProfile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> deleteProfile() async {
    final currentProfile = _currentProfile();
    if (currentProfile == null) return;

    emit(ProfileUpdateLoading(currentProfile));

    try {
      await _remoteDataSource.deleteProfile(currentProfile.userId);
      emit(ProfileDeleted());
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  TechnicianProfileModel? _currentProfile() {
    final s = state;
    if (s is ProfileLoaded) return s.profile;
    if (s is ProfileUpdateLoading) return s.profile;
    if (s is ProfileUpdated) return s.profile;
    return null;
  }
}
