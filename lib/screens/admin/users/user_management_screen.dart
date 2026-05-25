import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../utils/app_colors.dart';
import '../../../widgets/app_motion.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  static const String routeName = '/user-management';

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _searchText = '';

  Future<bool> _showConfirmDialog(
      {required String title, required String message}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppColors.error : AppColors.success,
    ));
  }

  Future<void> _sendPasswordReset(String email) async {
    if (email.isEmpty) {
      _showSnack('User email is missing.', error: true);
      return;
    }
    final confirm = await _showConfirmDialog(
      title: 'Send Password Reset',
      message: 'Send password reset email to $email?',
    );
    if (!confirm) return;
    try {
      await AuthService.sendPasswordResetEmail(email);
      if (!mounted) return;
      _showSnack('Password reset email sent to $email');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed: $e', error: true);
    }
  }

  Future<void> _changeRole(
      {required String uid, required String currentRole}) async {
    final newRole = currentRole == 'admin' ? 'user' : 'admin';
    final confirm = await _showConfirmDialog(
      title: 'Change Role',
      message: 'Change this user\'s role to $newRole?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.updateUserRole(uid: uid, role: newRole);
      if (!mounted) return;
      _showSnack('Role changed to $newRole');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed: $e', error: true);
    }
  }

  Future<void> _toggleStatus(
      {required String uid, required String currentStatus}) async {
    final newStatus = currentStatus == 'blocked' ? 'active' : 'blocked';
    final confirm = await _showConfirmDialog(
      title: 'Change Status',
      message: 'Change this user\'s status to $newStatus?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.updateUserStatus(uid: uid, status: newStatus);
      if (!mounted) return;
      _showSnack('Status changed to $newStatus');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed: $e', error: true);
    }
  }

  Future<void> _deleteUserData(
      {required String uid, required String email}) async {
    final currentUser = AuthService.currentUser;
    if (currentUser != null && currentUser.uid == uid) {
      _showSnack('You cannot delete your own admin data.', error: true);
      return;
    }
    final confirm = await _showConfirmDialog(
      title: 'Delete User Data',
      message:
          'This will delete Firestore data, donor profile, and blood requests for $email. Continue?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.deleteUserRelatedData(uid);
      await FirestoreService.deleteUserData(uid);
      if (!mounted) return;
      _showSnack('User Firestore data deleted.');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed: $e', error: true);
    }
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filterUsers(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    if (_searchText.trim().isEmpty) return docs;
    final query = _searchText.trim().toLowerCase();
    return docs.where((doc) {
      final data = doc.data();
      final email = (data['email'] ?? '').toString().toLowerCase();
      final name = (data['name'] ?? data['displayName'] ?? data['fullName'] ?? '')
          .toString()
          .toLowerCase();
      final role = (data['role'] ?? '').toString().toLowerCase();
      final status = (data['status'] ?? '').toString().toLowerCase();
      return email.contains(query) ||
          name.contains(query) ||
          role.contains(query) ||
          status.contains(query);
    }).toList();
  }

  Widget _buildUserCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final uid = (data['uid'] ?? doc.id).toString();
    final email = (data['email'] ?? '').toString();
    final name = (data['name'] ?? data['displayName'] ?? data['fullName'] ?? 'No name')
        .toString();
    final role = (data['role'] ?? 'user').toString();
    final status = (data['status'] ?? 'active').toString();
    final isAdmin = role == 'admin';
    final isBlocked = status == 'blocked';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isAdmin ? AppColors.warningLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              isAdmin
                  ? Icons.admin_panel_settings_rounded
                  : Icons.person_outline_rounded,
              color: isAdmin ? AppColors.warning : AppColors.primary,
              size: 22,
            ),
          ),
          title: Text(name,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(email,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Row(
                children: [
                  _RoleBadge(label: role, isAdmin: isAdmin),
                  const SizedBox(width: 6),
                  _StatusBadge(label: status, isBlocked: isBlocked),
                ],
              ),
            ],
          ),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.fingerprint_rounded,
                      size: 14, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('UID: $uid',
                        style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 11,
                            fontFamily: 'monospace')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.lock_reset_rounded,
                    label: 'Reset Password',
                    onTap: () => _sendPasswordReset(email),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: isAdmin
                        ? Icons.person_remove_alt_1_rounded
                        : Icons.admin_panel_settings_rounded,
                    label: isAdmin ? 'Make User' : 'Make Admin',
                    color: AppColors.warning,
                    bgColor: AppColors.warningLight,
                    onTap: () =>
                        _changeRole(uid: uid, currentRole: role),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    icon: isBlocked
                        ? Icons.check_circle_outline_rounded
                        : Icons.block_rounded,
                    label: isBlocked ? 'Activate' : 'Block',
                    color: isBlocked ? AppColors.success : AppColors.error,
                    bgColor: isBlocked
                        ? AppColors.successLight
                        : AppColors.errorLight,
                    onTap: () =>
                        _toggleStatus(uid: uid, currentStatus: status),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _deleteUserData(uid: uid, email: email),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  minimumSize: const Size(double.infinity, 46),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Delete User Data'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Note: This deletes Firestore data only. Firebase Auth accounts require Admin SDK.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('User Management'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _searchText = v),
              decoration: const InputDecoration(
                labelText: 'Search Users',
                hintText: 'Name, email, role or status…',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirestoreService.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}',
                        style: const TextStyle(color: AppColors.error)),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = _filterUsers(snapshot.data?.docs ?? []);
                if (docs.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.person_search_rounded,
                    title: 'No users found',
                    subtitle: 'Try a different search query.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 30 * index),
                      child: _buildUserCard(docs[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small helper widgets ─────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.label, required this.isAdmin});
  final String label;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.warningLight : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: isAdmin ? AppColors.warning : AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.isBlocked});
  final String label;
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isBlocked ? AppColors.errorLight : AppColors.successLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: isBlocked ? AppColors.error : AppColors.success,
              fontSize: 11,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
    this.bgColor = AppColors.primaryLight,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
