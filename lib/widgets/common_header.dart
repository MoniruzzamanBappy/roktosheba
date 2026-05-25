import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';

class CommonHeader extends StatelessWidget implements PreferredSizeWidget {
  const CommonHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = false,
    this.showLogout = false,
    this.actions,
    this.onLogout,
  });

  final String title;
  final String? subtitle;
  final bool showBackButton;
  final bool showLogout;
  final List<Widget>? actions;
  final VoidCallback? onLogout;

  @override
  Size get preferredSize => const Size.fromHeight(70);

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
    final List<Widget> headerActions = [...?actions];
    if (showLogout) {
      headerActions.add(
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton(
            tooltip: 'Logout',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.errorLight,
              foregroundColor: AppColors.error,
            ),
            onPressed: onLogout ?? () => _logout(context),
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
        ),
      );
    }

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 70,
      titleSpacing: 16,
      title: Row(
        children: [
          if (showBackButton)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.primary,
                ),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
              ),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    )),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: headerActions,
    );
  }
}
