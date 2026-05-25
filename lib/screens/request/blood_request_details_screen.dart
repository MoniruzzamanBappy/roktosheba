import 'package:flutter/material.dart';

import '../../models/blood_request_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class BloodRequestDetailsScreen extends StatefulWidget {
  const BloodRequestDetailsScreen({super.key, required this.request});

  final BloodRequestModel request;

  @override
  State<BloodRequestDetailsScreen> createState() =>
      _BloodRequestDetailsScreenState();
}

class _BloodRequestDetailsScreenState extends State<BloodRequestDetailsScreen> {
  bool _isClosing = false;

  bool get _isMyRequest {
    final user = AuthService.currentUser;
    return user != null && user.uid == widget.request.requestedBy;
  }

  Future<void> _closeRequest() async {
    setState(() => _isClosing = true);
    try {
      await FirestoreService.closeBloodRequest(
        widget.request.id,
      ).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Blood request closed successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to close request: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isClosing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Request Details')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero header
            FadeSlideIn(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                decoration: BoxDecoration(gradient: AppColors.heroGradient),
                child: Column(
                  children: [
                    ScaleFadeIn(
                      child: BloodGroupBadge(
                        bloodGroup: request.bloodGroup,
                        size: 90,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      request.patientName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_hospital_outlined,
                          color: Colors.white.withValues(alpha: 0.80),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${request.hospitalName}, ${request.district}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.80),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        UrgencyBadge(urgency: request.urgency),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            request.status,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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
                    delay: const Duration(milliseconds: 100),
                    child: const SectionHeader(title: 'Blood Info'),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: InfoTileCard(
                      icon: Icons.bloodtype_outlined,
                      title: 'Required Blood Group',
                      value: request.bloodGroup,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 170),
                    child: InfoTileCard(
                      icon: Icons.inventory_2_outlined,
                      title: 'Bags Needed',
                      value: '${request.bagsNeeded} bag(s)',
                    ),
                  ),

                  const SizedBox(height: 6),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: const SectionHeader(title: 'Location & Contact'),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 230),
                    child: InfoTileCard(
                      icon: Icons.local_hospital_outlined,
                      title: 'Hospital',
                      value: request.hospitalName,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 260),
                    child: InfoTileCard(
                      icon: Icons.location_city_outlined,
                      title: 'District',
                      value: request.district,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 290),
                    child: InfoTileCard(
                      icon: Icons.location_on_outlined,
                      title: 'Area',
                      value: request.area,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 320),
                    child: InfoTileCard(
                      icon: Icons.phone_outlined,
                      title: 'Contact Number',
                      value: request.contactNumber,
                    ),
                  ),

                  const SizedBox(height: 6),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 350),
                    child: const SectionHeader(title: 'Additional Info'),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 380),
                    child: InfoTileCard(
                      icon: Icons.note_alt_outlined,
                      title: 'Reason',
                      value: request.reason,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 410),
                    child: InfoTileCard(
                      icon: Icons.email_outlined,
                      title: 'Requester Email',
                      value: request.requesterEmail,
                      iconColor: AppColors.info,
                      iconBg: AppColors.infoLight,
                    ),
                  ),

                  const SizedBox(height: 24),

                  FadeSlideIn(
                    delay: const Duration(milliseconds: 450),
                    child: GradientButton(
                      label: 'Contact Requester',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Call this number: ${request.contactNumber}',
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      icon: Icons.call_rounded,
                    ),
                  ),

                  if (_isMyRequest) ...[
                    const SizedBox(height: 12),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 480),
                      child: OutlinedButton.icon(
                        onPressed: _isClosing ? null : _closeRequest,
                        icon: _isClosing
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Mark as Closed'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
