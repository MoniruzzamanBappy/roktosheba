import 'package:flutter/material.dart';

import '../../models/donor_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';
import 'donor_details_screen.dart';

class DonorListScreen extends StatefulWidget {
  const DonorListScreen({super.key, this.showHeader = true});

  final bool showHeader;

  static const String routeName = '/donor-list';

  @override
  State<DonorListScreen> createState() => _DonorListScreenState();
}

class _DonorListScreenState extends State<DonorListScreen> {
  final TextEditingController _districtController = TextEditingController();

  String? _selectedBloodGroup;
  String? _searchDistrict;

  final List<String> _bloodGroups = const [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
  ];

  @override
  void dispose() {
    _districtController.dispose();
    super.dispose();
  }

  void _searchDonors() {
    FocusScope.of(context).unfocus();
    setState(() => _searchDistrict = _districtController.text.trim());
  }

  void _clearSearch() {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedBloodGroup = null;
      _districtController.clear();
      _searchDistrict = null;
    });
  }

  void _openDonorDetails(DonorModel donor) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DonorDetailsScreen(donor: donor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showHeader
          ? AppBar(title: const Text('Find Blood Donor'))
          : null,
      body: SafeArea(
        child: Column(
          children: [
            // Filter card
            FadeSlideIn(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBloodGroup,
                            decoration: const InputDecoration(
                              labelText: 'Blood Group',
                              prefixIcon: Icon(Icons.bloodtype_outlined),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                            ),
                            items: _bloodGroups
                                .map((g) => DropdownMenuItem(
                                    value: g, child: Text(g)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedBloodGroup = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _districtController,
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              labelText: 'District',
                              hintText: 'e.g. Dhaka',
                              prefixIcon:
                                  Icon(Icons.location_city_outlined),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                            ),
                            onFieldSubmitted: (_) => _searchDonors(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _searchDonors,
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Search Donors'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          onPressed: _clearSearch,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                            foregroundColor: AppColors.primary,
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Donor list
            Expanded(
              child: StreamBuilder<List<DonorModel>>(
                stream: FirestoreService.getAvailableDonors(
                  bloodGroup: _selectedBloodGroup,
                  district: _searchDistrict,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Error: ${snapshot.error}',
                          style:
                              const TextStyle(color: AppColors.error),
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final donors = snapshot.data ?? [];

                  if (donors.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No donors found',
                      subtitle:
                          'Try changing blood group or district filter.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    itemCount: donors.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${donors.length} donor(s) found',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }
                      final donor = donors[index - 1];
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 40 * (index - 1)),
                        child: _DonorCard(
                          donor: donor,
                          onTap: () => _openDonorDetails(donor),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonorCard extends StatelessWidget {
  const _DonorCard({required this.donor, required this.onTap});

  final DonorModel donor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                BloodGroupBadge(bloodGroup: donor.bloodGroup, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donor.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            '${donor.area}, ${donor.district}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            donor.phone,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: donor.isAvailable
                        ? AppColors.success
                        : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
