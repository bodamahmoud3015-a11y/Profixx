import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:profix/Customer/Profile/Widget/ProfileMenuTile.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Screen/Terms%20Screen.dart';
import 'package:profix/File_Public/Location/Screen/LiveLocationPickerScreen.dart';
import 'package:profix/File_Public/Onbording/ProFixOnboardingScreen.dart';
import 'package:profix/Techincal/Profile/Screen/EditProfileBottomSheet.dart';
import 'package:profix/Techincal/Profile/Screen/ProfileLoading.dart';
import 'package:profix/Techincal/Profile/Widget/GlassButton.dart';
import 'package:profix/Techincal/Profile/Widget/GlassCard.dart';
import 'package:profix/Techincal/Profile/Widget/TechnicianProfileCubit.dart';
import 'package:profix/Techincal/Profile/model/ProfileModel.dart';

const Color kPrimary = Color(0xFF1A3A6B);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    context.read<TechnicianProfileCubit>().fetchProfile();
  }

  Future<void> _pickAndUploadImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile == null) return;
    final imageFile = File(pickedFile.path);
    context.read<TechnicianProfileCubit>().updateProfileImage(imageFile);
  }

  void _showEditSheet(TechnicianProfileModel profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TechnicianProfileCubit>(),
        child: EditProfileBottomSheet(profile: profile),
      ),
    );
  }

  void _confirmDelete(String userId) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delete Account',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Are you sure you want to delete your account? This action cannot be undone.',
                style: TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<TechnicianProfileCubit>().deleteProfile();
                    },
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF2F4F7),
      body: SafeArea(
        child: BlocConsumer<TechnicianProfileCubit, TechnicianProfileState>(
          listener: (context, state) {
            if (state is ProfileDeleted) {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (_) => false);
            } else if (state is ProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state is ProfileUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimary),
              );
            }

            TechnicianProfileModel? profile;
            bool isUploadingImage = false;

            if (state is ProfileLoaded) profile = state.profile;
            if (state is ProfileUpdateLoading) {
              profile = state.profile;
              isUploadingImage = true;
            }
            if (state is ProfileUpdated) profile = state.profile;

            if (profile == null) {
              return const Center(
                child: Text(
                  'No profile data',
                  style: TextStyle(color: Colors.black87),
                ),
              );
            }

            return _buildBody(profile, isUploadingImage);
          },
        ),
      ),
    );
  }

  Widget _buildBody(TechnicianProfileModel profile, bool isUploadingImage) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(profile, isUploadingImage),
          const SizedBox(height: 24),
          _buildMenuTile(
            icon: Icons.build_outlined,
            label: 'Service Categories',
            subtitle: profile.technicianTypeName,
            onTap: () {},
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Account'),
          const SizedBox(height: 10),
          _buildMenuTile(
            icon: Icons.location_on_outlined,
            label: 'My Addresses',
            subtitle: profile.city,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<TechnicianProfileCubit>(),
                    child: const LiveLocationPickerScreen(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          _buildMenuTile(
            icon: Icons.shield_outlined,
            label: 'Security & Privacy',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<TechnicianProfileCubit>(),
                    child: const TermsScreen(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Notifications'),
          const SizedBox(height: 10),
          _buildToggleTile(
            icon: Icons.notifications_outlined,
            label: 'New Requests',
            value: true,
            onChanged: (_) {},
          ),
          const SizedBox(height: 10),
          _buildToggleTile(
            icon: Icons.check_box_outlined,
            label: 'Status Updates',
            value: true,
            onChanged: (_) {},
          ),
          const SizedBox(height: 35),
          ProfileMenuTile(
            icon: Icons.logout_rounded,
            label: 'Logout',
            iconColor: kTextSecondary,
            onTap: () async {
              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProFixOnboardingScreen(),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: GlassButton(
              onTap: () => _confirmDelete(profile.userId),
              borderColor: Colors.redAccent.withOpacity(0.5),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, color: Colors.redAccent),
                  SizedBox(width: 8),
                  Text(
                    'Delete Account',
                    style: TextStyle(color: Colors.redAccent, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(TechnicianProfileModel profile, bool isUploadingImage) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      borderRadius: 24,
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: isUploadingImage ? null : _pickAndUploadImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: kPrimary.withOpacity(0.1),
                      backgroundImage:
                          profile.profileImage != null &&
                              profile.profileImage!.isNotEmpty
                          ? NetworkImage(profile.profileImage!)
                          : null,
                      child:
                          (profile.profileImage == null ||
                              profile.profileImage!.isEmpty)
                          ? Text(
                              profile.fullName.isNotEmpty
                                  ? profile.fullName[0].toUpperCase()
                                  : 'T',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: kPrimary,
                              ),
                            )
                          : null,
                    ),
                    if (isUploadingImage)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.35),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: kPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          profile.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: profile.status == 'Available'
                                ? Colors.green.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            profile.status,
                            style: TextStyle(
                              fontSize: 12,
                              color: profile.status == 'Available'
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _showEditSheet(profile),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kPrimary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kPrimary.withOpacity(0.15)),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: kPrimary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildContactRow(Icons.email_outlined, profile.email),
          const SizedBox(height: 8),
          _buildContactRow(Icons.phone_outlined, profile.phoneNumber),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: kPrimary),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 15, color: Colors.black87)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 16,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: kPrimary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: 16,
      child: Row(
        children: [
          Icon(icon, color: kPrimary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: kPrimary,
          ),
        ],
      ),
    );
  }
}
