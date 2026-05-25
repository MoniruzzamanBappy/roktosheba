import 'package:flutter/material.dart';

import '../../models/blood_request_model.dart';
import '../../models/donor_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';
import 'users/user_management_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  static const String routeName = '/admin-panel';

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  bool _isCheckingAdmin = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdminAccess();
  }

  Future<void> _checkAdminAccess() async {
    final user = AuthService.currentUser;
    if (user == null) {
      setState(() {
        _isAdmin = false;
        _isCheckingAdmin = false;
      });
      return;
    }
    final admin = await FirestoreService.isAdmin(user.uid);
    if (!mounted) return;
    setState(() {
      _isAdmin = admin;
      _isCheckingAdmin = false;
    });
  }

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

  Future<void> _deleteDonor(DonorModel donor) async {
    final confirm = await _showConfirmDialog(
      title: 'Delete Donor',
      message: 'Delete ${donor.name}?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.deleteDonor(donor.uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Donor deleted.'),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _closeRequest(BloodRequestModel request) async {
    final confirm = await _showConfirmDialog(
      title: 'Close Request',
      message: 'Mark this blood request as closed?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.closeBloodRequest(request.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Request closed.'),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _deleteRequest(BloodRequestModel request) async {
    final confirm = await _showConfirmDialog(
      title: 'Delete Request',
      message: 'Delete this blood request permanently?',
    );
    if (!confirm) return;
    try {
      await FirestoreService.deleteBloodRequest(request.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Request deleted.'),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  // ── Overview Tab ────────────────────────────────────────────────────────────
  Widget _overviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: const SectionHeader(
                title: 'Dashboard Overview',
                subtitle: 'Live statistics of RoktoSheba'),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: _StatCard(
              title: 'Total Users',
              future: FirestoreService.getUsersCount(),
              icon: Icons.people_outline_rounded,
              color: AppColors.info,
              bgColor: AppColors.infoLight,
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: _StatCard(
              title: 'Total Donors',
              future: FirestoreService.getDonorsCount(),
              icon: Icons.volunteer_activism_rounded,
              color: AppColors.primary,
              bgColor: AppColors.primaryLight,
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _StatCard(
              title: 'Blood Requests',
              future: FirestoreService.getBloodRequestsCount(),
              icon: Icons.bloodtype_rounded,
              color: AppColors.error,
              bgColor: AppColors.errorLight,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 260),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Use the tabs above to manage users, donors, and blood requests.',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Donors Tab ───────────────────────────────────────────────────────────────
  Widget _donorsTab() {
    return StreamBuilder<List<DonorModel>>(
      stream: FirestoreService.getAllDonors(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
              child: Text('Error: ${snapshot.error}',
                  style: const TextStyle(color: AppColors.error)));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final donors = snapshot.data ?? [];
        if (donors.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.volunteer_activism_outlined,
            title: 'No donors yet',
            subtitle: 'Donors will appear here once registered.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: donors.length,
          itemBuilder: (context, index) {
            final donor = donors[index];
            return FadeSlideIn(
              delay: Duration(milliseconds: 40 * index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  leading:
                      BloodGroupBadge(bloodGroup: donor.bloodGroup, size: 48),
                  title: Text(donor.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  subtitle: Text(
                      '${donor.phone}\n${donor.area}, ${donor.district}',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.4)),
                  isThreeLine: true,
                  trailing: IconButton(
                    onPressed: () => _deleteDonor(donor),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.errorLight,
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Requests Tab ─────────────────────────────────────────────────────────────
  Widget _requestsTab() {
    return StreamBuilder<List<BloodRequestModel>>(
      stream: FirestoreService.getAllBloodRequests(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
              child: Text('Error: ${snapshot.error}',
                  style: const TextStyle(color: AppColors.error)));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final requests = snapshot.data ?? [];
        if (requests.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.inbox_outlined,
            title: 'No blood requests',
            subtitle: 'Requests will appear here once created.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            return FadeSlideIn(
              delay: Duration(milliseconds: 40 * index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  leading:
                      BloodGroupBadge(bloodGroup: req.bloodGroup, size: 48),
                  title: Text(req.patientName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(req.hospitalName,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 4),
                      UrgencyBadge(urgency: req.urgency),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        color: AppColors.textSecondary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    onSelected: (value) {
                      if (value == 'close') _closeRequest(req);
                      if (value == 'delete') _deleteRequest(req);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'close',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline_rounded,
                                size: 18, color: AppColors.success),
                            SizedBox(width: 8),
                            Text('Mark Closed'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppColors.error),
                            SizedBox(width: 8),
                            Text('Delete',
                                style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAdmin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Panel')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline_rounded,
                      color: AppColors.error, size: 40),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Access Denied',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You are not an admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Admin Panel'),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 12),
            tabs: const [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Overview'),
              Tab(icon: Icon(Icons.people_outline_rounded), text: 'Users'),
              Tab(icon: Icon(Icons.volunteer_activism), text: 'Donors'),
              Tab(icon: Icon(Icons.bloodtype_outlined), text: 'Requests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _overviewTab(),
            const UserManagementScreen(),
            _donorsTab(),
            _requestsTab(),
          ],
        ),
      ),
    );
  }
}

// ── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.future,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  final String title;
  final Future<int> future;
  final IconData icon;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
              snapshot.connectionState == ConnectionState.waiting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      count.toString(),
                      style: TextStyle(
                        color: color,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}
