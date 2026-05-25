import 'package:flutter/material.dart';

import '../../models/donor_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class DonorDetailsScreen extends StatelessWidget {
  const DonorDetailsScreen({super.key, required this.donor});

  final DonorModel donor;

  void _contactDonor(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Call this number: ${donor.phone}'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Donor Details')),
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
                        bloodGroup: donor.bloodGroup,
                        size: 90,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      donor.name,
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
                          Icons.location_on_outlined,
                          color: Colors.white.withValues(alpha: 0.80),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${donor.area}, ${donor.district}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.80),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            donor.isAvailable
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            donor.isAvailable
                                ? 'Available for Donation'
                                : 'Currently Unavailable',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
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
                    delay: const Duration(milliseconds: 100),
                    child: const SectionHeader(title: 'Contact Information'),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 150),
                    child: InfoTileCard(
                      icon: Icons.phone_outlined,
                      title: 'Phone Number',
                      value: donor.phone,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 190),
                    child: InfoTileCard(
                      icon: Icons.email_outlined,
                      title: 'Email Address',
                      value: donor.email,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 230),
                    child: const SectionHeader(title: 'Donor Details'),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 270),
                    child: InfoTileCard(
                      icon: Icons.bloodtype_outlined,
                      title: 'Blood Group',
                      value: donor.bloodGroup,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 300),
                    child: InfoTileCard(
                      icon: Icons.location_city_outlined,
                      title: 'District',
                      value: donor.district,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 330),
                    child: InfoTileCard(
                      icon: Icons.location_on_outlined,
                      title: 'Area',
                      value: donor.area,
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 360),
                    child: InfoTileCard(
                      icon: Icons.calendar_today_outlined,
                      title: 'Last Donation Date',
                      value: donor.lastDonationDate,
                    ),
                  ),

                  const SizedBox(height: 24),

                  FadeSlideIn(
                    delay: const Duration(milliseconds: 400),
                    child: GradientButton(
                      label: 'Contact Donor',
                      onPressed: donor.phone.isEmpty
                          ? null
                          : () => _contactDonor(context),
                      icon: Icons.call_rounded,
                    ),
                  ),

                  const SizedBox(height: 12),

                  FadeSlideIn(
                    delay: const Duration(milliseconds: 430),
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Back to Donor List'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
