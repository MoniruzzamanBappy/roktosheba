import 'package:flutter/material.dart';
import 'package:roktosheba/screens/dashboard/dashboard_screen.dart';
import 'package:roktosheba/services/notification_service.dart';

import '../../models/blood_request_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class CreateBloodRequestScreen extends StatefulWidget {
  const CreateBloodRequestScreen({super.key});

  static const String routeName = '/create-blood-request';

  @override
  State<CreateBloodRequestScreen> createState() =>
      _CreateBloodRequestScreenState();
}

class _CreateBloodRequestScreenState
    extends State<CreateBloodRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _bagsNeededController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _districtController = TextEditingController();
  final _areaController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _reasonController = TextEditingController();

  bool _isLoading = false;
  String? _selectedBloodGroup;
  String _selectedUrgency = 'Normal';

  final List<String> _bloodGroups = const [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
  ];
  final List<String> _urgencyLevels = const ['Normal', 'Urgent', 'Emergency'];

  @override
  void dispose() {
    _patientNameController.dispose();
    _bagsNeededController.dispose();
    _hospitalNameController.dispose();
    _districtController.dispose();
    _areaController.dispose();
    _contactNumberController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String? _required(String? value, String name) {
    if (value == null || value.trim().isEmpty) return '$name is required';
    return null;
  }

  Color _urgencyColor(String urgency) {
    switch (urgency) {
      case 'Emergency':
        return AppColors.error;
      case 'Urgent':
        return AppColors.warning;
      default:
        return AppColors.success;
    }
  }

  Future<void> _createBloodRequest() async {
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
      final request = BloodRequestModel(
        id: '',
        patientName: _patientNameController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        bagsNeeded: int.parse(_bagsNeededController.text.trim()),
        hospitalName: _hospitalNameController.text.trim(),
        district: _districtController.text.trim(),
        area: _areaController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        reason: _reasonController.text.trim(),
        urgency: _selectedUrgency,
        status: 'Open',
        requestedBy: user.uid,
        requesterEmail: user.email ?? '',
        createdAt: now,
        updatedAt: now,
      );
      await FirestoreService.createBloodRequest(request)
          .timeout(const Duration(seconds: 15));
      await NotificationService.showBloodRequestNotification(
        bloodGroup: _selectedBloodGroup!,
        district: _districtController.text.trim(),
        hospitalName: _hospitalNameController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Blood request created successfully!'),
        backgroundColor: AppColors.success,
      ));
      Navigator.pushNamedAndRemoveUntil(
          context, DashboardScreen.routeName, (r) => false);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to create request: $error'),
        backgroundColor: AppColors.error,
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Create Blood Request')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                FadeSlideIn(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFDC2626), Color(0xFFF87171)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.28),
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
                          child: const Icon(Icons.bloodtype_rounded,
                              size: 36, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        const Text('Need Blood?',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text(
                          'Create a request so donors can contact you',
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

                // Patient info
                FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: const SectionHeader(title: 'Patient Information')),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: TextFormField(
                    controller: _patientNameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Patient Name',
                      hintText: 'Enter patient name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => _required(v, 'Patient name'),
                  ),
                ),
                const SizedBox(height: 12),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 170),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedBloodGroup,
                          decoration: const InputDecoration(
                            labelText: 'Blood Group',
                            prefixIcon: Icon(Icons.bloodtype_outlined),
                          ),
                          items: _bloodGroups
                              .map((g) => DropdownMenuItem(
                                  value: g, child: Text(g)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedBloodGroup = v),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _bagsNeededController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Bags Needed',
                            hintText: 'e.g. 2',
                            prefixIcon:
                                Icon(Icons.inventory_2_outlined),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Required';
                            }
                            final bags = int.tryParse(v.trim());
                            if (bags == null || bags <= 0) {
                              return 'Enter a valid number';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Location
                FadeSlideIn(
                    delay: const Duration(milliseconds: 210),
                    child: const SectionHeader(
                        title: 'Hospital & Location')),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  child: TextFormField(
                    controller: _hospitalNameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Hospital Name',
                      hintText: 'e.g. Dhaka Medical College Hospital',
                      prefixIcon: Icon(Icons.local_hospital_outlined),
                    ),
                    validator: (v) => _required(v, 'Hospital name'),
                  ),
                ),
                const SizedBox(height: 12),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 270),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _districtController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'District',
                            hintText: 'e.g. Dhaka',
                            prefixIcon:
                                Icon(Icons.location_city_outlined),
                          ),
                          validator: (v) => _required(v, 'District'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _areaController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Area',
                            hintText: 'e.g. Shahbag',
                            prefixIcon:
                                Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => _required(v, 'Area'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  child: TextFormField(
                    controller: _contactNumberController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Contact Number',
                      hintText: 'Enter contact number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Contact number is required';
                      }
                      if (v.trim().length < 10) {
                        return 'Enter a valid contact number';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 22),

                // Urgency & Reason
                FadeSlideIn(
                    delay: const Duration(milliseconds: 330),
                    child:
                        const SectionHeader(title: 'Urgency & Reason')),

                // Urgency selector chips
                FadeSlideIn(
                  delay: const Duration(milliseconds: 360),
                  child: Row(
                    children: _urgencyLevels.map((level) {
                      final selected = _selectedUrgency == level;
                      final color = _urgencyColor(level);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedUrgency = level),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color.withValues(alpha: 0.12)
                                    : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? color
                                      : AppColors.border,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    level == 'Emergency'
                                        ? Icons.emergency_rounded
                                        : level == 'Urgent'
                                            ? Icons
                                                .priority_high_rounded
                                            : Icons
                                                .check_circle_outline_rounded,
                                    color: selected
                                        ? color
                                        : AppColors.textLight,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    level,
                                    style: TextStyle(
                                      color: selected
                                          ? color
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 400),
                  child: TextFormField(
                    controller: _reasonController,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Reason',
                      hintText:
                          'e.g. Surgery, accident, emergency case',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                    validator: (v) => _required(v, 'Reason'),
                  ),
                ),

                const SizedBox(height: 28),

                FadeSlideIn(
                  delay: const Duration(milliseconds: 440),
                  child: GradientButton(
                    label: 'Create Blood Request',
                    onPressed: _createBloodRequest,
                    icon: Icons.bloodtype_rounded,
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
