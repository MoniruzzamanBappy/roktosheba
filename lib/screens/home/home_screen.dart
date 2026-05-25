import 'package:flutter/material.dart';

import '../../screens/admin/admin_panel_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/donor/become_donor_screen.dart';
import '../../screens/donor/donor_list_screen.dart';
import '../../screens/request/blood_request_list_screen.dart';
import '../../screens/request/create_blood_request_screen.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.showHeader = true});

  final bool showHeader;

  static const String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _notificationInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    if (_notificationInitialized) return;
    _notificationInitialized = true;
    try {
      await NotificationService.initialize();
    } catch (error) {
      debugPrint('Notification init failed: $error');
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context, LoginScreen.routeName, (r) => false);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Logout failed: $error'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showHeader
          ? AppBar(
              title: const Text('RoktoSheba'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: IconButton(
                    style: IconButton.styleFrom(
                        backgroundColor: AppColors.errorLight,
                        foregroundColor: AppColors.error),
                    onPressed: () => _logout(context),
                    icon: const Icon(Icons.logout_rounded, size: 20),
                  ),
                ),
              ],
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero greeting card
            FadeSlideIn(
              delay: const Duration(milliseconds: 60),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bloodtype_rounded,
                          size: 32, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome to RoktoSheba',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? 'Guest',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.80),
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            FadeSlideIn(
              delay: const Duration(milliseconds: 140),
              child: const SectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'What would you like to do?'),
            ),

            // Action grid
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              child: _ActionGrid(
                onBecomeDonor: () =>
                    Navigator.pushNamed(context, BecomeDonorScreen.routeName),
                onFindDonor: () =>
                    Navigator.pushNamed(context, DonorListScreen.routeName),
                onCreateRequest: () => Navigator.pushNamed(
                    context, CreateBloodRequestScreen.routeName),
                onViewRequests: () => Navigator.pushNamed(
                    context, BloodRequestListScreen.routeName),
              ),
            ),

            const SizedBox(height: 8),

            // Admin panel (conditional)
            FutureBuilder<bool>(
              future: user == null
                  ? Future.value(false)
                  : FirestoreService.isAdmin(user.uid),
              builder: (context, snapshot) {
                if (!(snapshot.data ?? false)) return const SizedBox.shrink();
                return FadeSlideIn(
                  delay: const Duration(milliseconds: 340),
                  child: _ActionCard(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'Admin Panel',
                    subtitle: 'Manage users, donors & requests',
                    iconColor: AppColors.warning,
                    iconBg: AppColors.warningLight,
                    onTap: () => Navigator.pushNamed(
                        context, AdminPanelScreen.routeName),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            FadeSlideIn(
              delay: const Duration(milliseconds: 380),
              child: OutlinedButton.icon(
                onPressed: () {
                  NotificationService.showLocalNotification(
                    title: 'RoktoSheba Test',
                    body: 'Notification system is working.',
                  );
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Test Notification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Action 2x2 Grid ────────────────────────────────────────────────────────
class _ActionGrid extends StatelessWidget {
  const _ActionGrid({
    required this.onBecomeDonor,
    required this.onFindDonor,
    required this.onCreateRequest,
    required this.onViewRequests,
  });

  final VoidCallback onBecomeDonor;
  final VoidCallback onFindDonor;
  final VoidCallback onCreateRequest;
  final VoidCallback onViewRequests;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.15,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _GridCard(
          icon: Icons.volunteer_activism_rounded,
          label: 'Become Donor',
          description: 'Register as blood donor',
          gradient: const LinearGradient(
            colors: [Color(0xFFE11D48), Color(0xFFFB7185)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: onBecomeDonor,
        ),
        _GridCard(
          icon: Icons.search_rounded,
          label: 'Find Donor',
          description: 'Search by blood group',
          gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: onFindDonor,
        ),
        _GridCard(
          icon: Icons.bloodtype_rounded,
          label: 'Need Blood',
          description: 'Create blood request',
          gradient: const LinearGradient(
            colors: [Color(0xFFDC2626), Color(0xFFF87171)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: onCreateRequest,
        ),
        _GridCard(
          icon: Icons.list_alt_rounded,
          label: 'Requests',
          description: 'View open requests',
          gradient: const LinearGradient(
            colors: [Color(0xFF16A34A), Color(0xFF4ADE80)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onTap: onViewRequests,
        ),
      ],
    );
  }
}

class _GridCard extends StatelessWidget {
  const _GridCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (gradient as LinearGradient)
                    .colors
                    .first
                    .withValues(alpha: 0.30),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 2),
                  Text(description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            fontSize: 15,
                          )),
                      const SizedBox(height: 3),
                      Text(subtitle,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textLight, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
