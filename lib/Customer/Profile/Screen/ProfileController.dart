import 'dart:io';
import 'package:flutter/material.dart';
import 'package:profix/Customer/Profile/Models/ProfileModelCustomer.dart';
import 'package:profix/Customer/Profile/Models/ProfileStatus.dart';
import 'package:profix/Customer/Profile/Services/ProfileApiService.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ProfileController extends ChangeNotifier {
  ProfileModelCustomer? _profile;
  ProfileStatus _status = ProfileStatus.idle;
  String _errorMessage = '';

  ProfileModelCustomer? get profile => _profile;
  ProfileStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isLoading => _status == ProfileStatus.loading;

  Future<void> loadProfile() async {
    _setStatus(ProfileStatus.loading);
    try {
      _profile = await ProfileApiService.getProfile();
      _setStatus(ProfileStatus.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ProfileStatus.error);
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> fields) async {
    if (_profile == null) return false;
    _setStatus(ProfileStatus.loading);
    try {
      await ProfileApiService.updateProfile(
        userId: _profile!.userId,
        fields: fields,
      );
      _profile = _profile!.copyWith(
        fullName: fields['fullName'],
        email: fields['email'],
        phoneNumber: fields['phoneNumber'],
        address: fields['address'],
        city: fields['city'],
        country: fields['country'],
      );
      _setStatus(ProfileStatus.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ProfileStatus.error);
      return false;
    }
  }

  Future<bool> updateProfileWithImage({
    required Map<String, String> fields,
    required File imageFile,
  }) async {
    if (_profile == null) return false;
    _setStatus(ProfileStatus.loading);
    try {
      await ProfileApiService.updateProfileWithImage(
        userId: _profile!.userId,
        fields: fields,
        imageFile: imageFile,
      );
      await loadProfile();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ProfileStatus.error);
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    if (_profile == null) return false;
    _setStatus(ProfileStatus.loading);
    try {
      await ProfileApiService.deleteProfile(_profile!.userId);
      await TokenStorage.clearTokens();
      _profile = null;
      _setStatus(ProfileStatus.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ProfileStatus.error);
      return false;
    }
  }

  void _setStatus(ProfileStatus s) {
    _status = s;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    _status = ProfileStatus.idle;
    notifyListeners();
  }
}
