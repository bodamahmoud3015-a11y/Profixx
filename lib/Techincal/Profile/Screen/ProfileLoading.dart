import 'package:profix/Techincal/Profile/model/ProfileModel.dart';

abstract class TechnicianProfileState {}

class ProfileInitial extends TechnicianProfileState {}

class ProfileLoading extends TechnicianProfileState {}

class ProfileLoaded extends TechnicianProfileState {
  final TechnicianProfileModel profile;
  ProfileLoaded(this.profile);
}

class ProfileUpdateLoading extends TechnicianProfileState {
  final TechnicianProfileModel profile;
  ProfileUpdateLoading(this.profile);
}

class ProfileUpdated extends TechnicianProfileState {
  final TechnicianProfileModel profile;
  ProfileUpdated(this.profile);
}

class ProfileDeleted extends TechnicianProfileState {}

class ProfileError extends TechnicianProfileState {
  final String message;
  ProfileError(this.message);
}
