import 'package:flutter/material.dart';

import '../../models/blood_request_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';
import 'blood_request_details_screen.dart';

class BloodRequestListScreen extends StatefulWidget {
  const BloodRequestListScreen({super.key, this.showHeader = true});

  final bool showHeader;

  static const String routeName = '/blood-request-list';

  @override
  State<BloodRequestListScreen> createState() =>
      _BloodRequestListScreenState();
}

class _BloodRequestListScreenState extends State<BloodRequestListScreen> {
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

  void _searchRequests() {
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

  void _openRequestDetails(BloodRequestModel request) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => BloodRequestDetailsScreen(request: request)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showHeader
          ? AppBar(title: const Text('Blood Requests'))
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
                              prefixIcon:
                                  Icon(Icons.bloodtype_outlined),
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
                            onFieldSubmitted: (_) => _searchRequests(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _searchRequests,
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Search Requests'),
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

            // List
            Expanded(
              child: StreamBuilder<List<BloodRequestModel>>(
                stream: FirestoreService.getBloodRequests(
                  bloodGroup: _selectedBloodGroup,
                  district: _searchDistrict,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}',
                          style:
                              const TextStyle(color: AppColors.error)),
                    );
                  }
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final requests = snapshot.data ?? [];

                  if (requests.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.inbox_outlined,
                      title: 'No blood requests',
                      subtitle:
                          'Try changing blood group or district filter.',
                    );
                  }

                  return ListView.builder(
                    padding:
                        const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    itemCount: requests.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${requests.length} request(s) found',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }
                      final req = requests[index - 1];
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 40 * (index - 1)),
                        child: _RequestCard(
                          request: req,
                          onTap: () => _openRequestDetails(req),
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

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.onTap});

  final BloodRequestModel request;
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
                BloodGroupBadge(bloodGroup: request.bloodGroup, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.patientName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.local_hospital_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              request.hospitalName,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            '${request.area}, ${request.district}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${request.bagsNeeded} bag',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    UrgencyBadge(urgency: request.urgency),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
