import 'package:flutter/material.dart';
import 'package:profix/File_Public/Location/Screen/LiveLocationPickerScreen.dart';
import 'package:profix/Customer/MyReviwes/Screen/ReviewsScreen.dart';
import 'package:profix/Customer/Profile/Models/ProfileModelCustomer.dart';
import 'package:profix/Customer/Profile/Models/ProfileStatus.dart';
import 'package:profix/Customer/Profile/Screen/EditProfileSheet.dart';
import 'package:profix/Customer/Profile/Screen/ProfileController.dart';
import 'package:profix/Customer/Profile/Widget/GlassContainer.dart';
import 'package:profix/Customer/Profile/Widget/IconColors.dart';
import 'package:profix/Customer/Profile/Widget/ProfileMenuTile.dart';
import 'package:profix/Customer/Scurity%20&%20privacy/Screen/Terms%20Screen.dart';
import 'package:profix/File_Public/Chat/Screen/ChatScreen.dart';
import 'package:profix/File_Public/Onbording/ProFixOnboardingScreen.dart';

class ProfileScreenCustomer extends StatefulWidget {
  const ProfileScreenCustomer({super.key});

  @override
  State<ProfileScreenCustomer> createState() => _ProfileScreenCustomerState();
}

class _ProfileScreenCustomerState extends State<ProfileScreenCustomer> {
  final ProfileController _profileCtrl = ProfileController();

  @override
  void initState() {
    super.initState();
    _profileCtrl.loadProfile();
  }

  @override
  void dispose() {
    _profileCtrl.dispose();
    super.dispose();
  }

  Future<void> _openEditSheet(ProfileModelCustomer profile) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(0, 0, 0, 0),
      builder: (_) =>
          EditProfileSheet(profile: profile, controller: _profileCtrl),
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Account',
          style: TextStyle(fontWeight: FontWeight.w800, color: kTextPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
          style: TextStyle(color: kTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: kPrimary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: kDanger),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _profileCtrl.deleteAccount();
      if (success && mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/onboarding', (_) => false);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_profileCtrl.errorMessage),
            backgroundColor: kDanger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _profileCtrl,
      builder: (context, _) {
        if (_profileCtrl.isLoading && _profileCtrl.profile == null) {
          return Scaffold(
            backgroundColor: kBgTop,
            body: Container(
              decoration: GlassBackgrounds.lightGradient,
              child: const Center(
                child: CircularProgressIndicator(
                  color: kPrimary,
                  strokeWidth: 2.4,
                ),
              ),
            ),
          );
        }

        if (_profileCtrl.status == ProfileStatus.error &&
            _profileCtrl.profile == null) {
          return Scaffold(
            backgroundColor: kBgTop,
            body: Container(
              decoration: GlassBackgrounds.lightGradient,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: kDanger,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _profileCtrl.errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kTextSecondary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _profileCtrl.loadProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final profile = _profileCtrl.profile!;
        final imageUrl = profile.profileImage != null
            ? 'https://profixapi.runasp.net${profile.profileImage}'
            : null;

        return Scaffold(
          backgroundColor: kBgTop,
          body: Container(
            decoration: GlassBackgrounds.lightGradient,
            child: Stack(
              children: [
                Positioned(
                  top: -80,
                  right: -60,
                  child: GlassBackgrounds.glowOrb(
                    240,
                    kPrimary.withOpacity(0.10),
                  ),
                ),
                Positioned(
                  top: 320,
                  left: -80,
                  child: GlassBackgrounds.glowOrb(
                    200,
                    kSuccess.withOpacity(0.07),
                  ),
                ),
                Positioned(
                  bottom: 140,
                  right: -60,
                  child: GlassBackgrounds.glowOrb(
                    220,
                    kPrimary.withOpacity(0.08),
                  ),
                ),

                SafeArea(
                  bottom: false,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          child: GlassContainer(
                            borderRadius: 24,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: kPrimary.withOpacity(0.08),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.9),
                                      width: 1.4,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: imageUrl != null
                                        ? Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                  Icons.person_rounded,
                                                  color: kTextFaint,
                                                  size: 26,
                                                ),
                                          )
                                        : const Icon(
                                            Icons.person_rounded,
                                            color: kTextFaint,
                                            size: 26,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(
                                        profile.fullName,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: kTextPrimary,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      _InfoRow(
                                        icon: Icons.email_outlined,
                                        value: profile.email,
                                      ),
                                      const SizedBox(height: 2),
                                      _InfoRow(
                                        icon: Icons.phone_outlined,
                                        value: profile.phoneNumber,
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _openEditSheet(profile),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: kPrimary.withOpacity(0.08),
                                      border: Border.all(
                                        color: kPrimary.withOpacity(0.18),
                                        width: 1,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                      color: kPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionTitle('Account'),
                              ProfileMenuTile(
                                icon: Icons.location_on_outlined,
                                label: 'My Addresses',
                                iconColor: IconColors.orange,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LiveLocationPickerScreen(
                                      onLocationConfirmed: (lat, lng) {
                                        print('Lat: $lat, Lng: $lng');
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              ProfileMenuTile(
                                icon: Icons.chat_bubble_outline,
                                label: 'My Reviews',
                                iconColor: IconColors.purple,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ReviewsScreen(),
                                  ),
                                ),
                              ),
                              ProfileMenuTile(
                                icon: Icons.shield_outlined,
                                label: 'Security & Privacy',
                                iconColor: IconColors.green,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const TermsScreen(),
                                  ),
                                ),
                              ),
                              const SectionTitle('Help & Support'),
                              ProfileMenuTile(
                                icon: Icons.help_outline,
                                label: 'Help Center',
                                iconColor: IconColors.teal,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ChatScreen(),
                                  ),
                                ),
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
                                        builder: (_) =>
                                            const ProFixOnboardingScreen(),
                                      ),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: _confirmDelete,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kDanger.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: kDanger.withOpacity(0.22),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: const [
                                      Icon(
                                        Icons.delete_outline_rounded,
                                        color: kDanger,
                                        size: 20,
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Delete Account',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: kDanger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;
  const _InfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: kTextSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: kTextSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
