import 'package:flutter/material.dart';
import 'package:roktosheba/screens/dashboard/dashboard_screen.dart';

import '../../models/donor_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class BecomeDonorScreen extends StatefulWidget {
  const BecomeDonorScreen({super.key});

  static const String routeName = '/become-donor';

  @override
  State<BecomeDonorScreen> createState() => _BecomeDonorScreenState();
}

class _BecomeDonorScreenState extends State<BecomeDonorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _districtController = TextEditingController();
  final _areaController = TextEditingController();
  final _lastDonationDateController = TextEditingController();

  bool _isLoading = false;
  bool _isAvailable = true;
  String? _selectedBloodGroup;

  final List<String> _bloodGroups = const [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    _nameController.text = user?.displayName ?? '';
    _emailController.text = user?.email ?? '';
    _loadExistingDonorProfile();
  }

  Future<void> _loadExistingDonorProfile() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      final donor = await FirestoreService.getDonorProfile(user.uid);
      if (donor == null || !mounted) return;
      setState(() {
        _nameController.text = donor.name;
        _emailController.text = donor.email;
        _phoneController.text = donor.phone;
        _selectedBloodGroup = donor.bloodGroup;
        _districtController.text = donor.district;
        _areaController.text = donor.area;
        _lastDonationDateController.text = donor.lastDonationDate;
        _isAvailable = donor.isAvailable;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _districtController.dispose();
    _areaController.dispose();
    _lastDonationDateController.dispose();
    super.dispose();
  }

  Future<void> _pickLastDonationDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _lastDonationDateController.text =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
    });
  }

  Future<void> _saveDonorProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AuthService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please login first.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final donor = DonorModel(
        uid: user.uid,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        district: _districtController.text.trim(),
        area: _areaController.text.trim(),
        lastDonationDate: _lastDonationDateController.text.trim(),
        isAvailable: _isAvailable,
        createdAt: now,
        updatedAt: now,
      );
      await FirestoreService.saveDonorProfile(donor)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Donor profile saved successfully!'),
        backgroundColor: AppColors.success,
      ));
      Navigator.pushNamedAndRemoveUntil(
          context, DashboardScreen.routeName, (r) => false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to save donor profile: $error'),
        backgroundColor: AppColors.error,
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _required(String? value, String name) {
    if (value == null || value.trim().isEmpty) return '$name is required';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Donor Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Header
                FadeSlideIn(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.28),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.volunteer_activism_rounded,
                              size: 36, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        const Text('Become a Blood Donor',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(
                          'Complete your profile to help people find you',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: const SectionHeader(title: 'Personal Info')),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter your full name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => _required(v, 'Full name'),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: TextFormField(
                    controller: _emailController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 210),
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      hintText: 'Enter your phone number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Phone number is required';
                      }
                      if (v.trim().length < 10) return 'Enter a valid phone number';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 22),
                FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
                    child: const SectionHeader(title: 'Donation Details')),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 270),
                  child: DropdownButtonFormField<String>(
                    value: _selectedBloodGroup,
                    decoration: const InputDecoration(
                      labelText: 'Blood Group',
                      prefixIcon: Icon(Icons.bloodtype_outlined),
                    ),
                    items: _bloodGroups
                        .map((g) =>
                            DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedBloodGroup = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Blood group is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _districtController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'District',
                      hintText: 'e.g. Dhaka',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    validator: (v) => _required(v, 'District'),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 330),
                  child: TextFormField(
                    controller: _areaController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Area',
                      hintText: 'e.g. Mirpur',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) => _required(v, 'Area'),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 360),
                  child: TextFormField(
                    controller: _lastDonationDateController,
                    readOnly: true,
                    onTap: _pickLastDonationDate,
                    decoration: const InputDecoration(
                      labelText: 'Last Donation Date',
                      hintText: 'Select date',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    validator: (v) =>
                        _required(v, 'Last donation date'),
                  ),
                ),

                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 390),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: SwitchListTile(
                      value: _isAvailable,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      title: const Text('Available for donation',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          )),
                      subtitle: Text(
                        _isAvailable
                            ? 'People can contact you for blood donation'
                            : 'You are temporarily unavailable',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                      onChanged: (v) =>
                          setState(() => _isAvailable = v),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 430),
                  child: GradientButton(
                    label: 'Save Donor Profile',
                    onPressed: _saveDonorProfile,
                    icon: Icons.save_rounded,
                    isLoading: _isLoading,
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
