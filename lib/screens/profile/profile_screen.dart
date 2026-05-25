import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/common_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.showHeader = true});

  static const String routeName = '/profile';

  final bool showHeader;

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final initial = (user?.displayName?.isNotEmpty == true)
        ? user!.displayName![0].toUpperCase()
        : (user?.email?.isNotEmpty == true)
        ? user!.email![0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showHeader
          ? CommonHeader(
              title: 'My Profile',
              showLogout: true,
              onLogout: () => _logout(context),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Profile header
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  decoration: BoxDecoration(gradient: AppColors.heroGradient),
                  child: Column(
                    children: [
                      Hero(
                        tag: 'profile_avatar',
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.6),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.20),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            image: user?.photoURL != null
                                ? DecorationImage(
                                    image: NetworkImage(user!.photoURL!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: user?.photoURL == null
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.displayName ?? 'RoktoSheba User',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user?.email ?? 'No email found',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.80),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              user?.emailVerified == true
                                  ? Icons.verified_rounded
                                  : Icons.info_outline_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user?.emailVerified == true
                                  ? 'Verified Account'
                                  : 'Not Verified',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: const SectionHeader(title: 'Account Details'),
                    ),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      child: InfoTileCard(
                        icon: Icons.email_outlined,
                        title: 'Email Address',
                        value: user?.email ?? 'Not available',
                      ),
                    ),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 260),
                      child: InfoTileCard(
                        icon: Icons.verified_user_outlined,
                        title: 'Email Verified',
                        value: user?.emailVerified == true ? 'Yes ✓' : 'No',
                        iconColor: user?.emailVerified == true
                            ? AppColors.success
                            : AppColors.warning,
                        iconBg: user?.emailVerified == true
                            ? AppColors.successLight
                            : AppColors.warningLight,
                      ),
                    ),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 300),
                      child: InfoTileCard(
                        icon: Icons.badge_outlined,
                        title: 'User ID',
                        value: user?.uid ?? 'N/A',
                        iconColor: AppColors.info,
                        iconBg: AppColors.infoLight,
                      ),
                    ),

                    const SizedBox(height: 24),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: ElevatedButton.icon(
                        onPressed: () => _logout(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
