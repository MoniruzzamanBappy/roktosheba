import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';

// ─────────────────────────────────────────────
//  Date & Time Helpers
// ─────────────────────────────────────────────
String formatDate(DateTime? date) {
  if (date == null) return 'N/A';
  return DateFormat('dd MMM yyyy').format(date);
}

String formatDateTime(DateTime? date) {
  if (date == null) return 'N/A';
  return DateFormat('dd MMM yyyy • hh:mm a').format(date);
}

String timeAgo(DateTime? date) {
  if (date == null) return 'N/A';
  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatDate(date);
}

// ─────────────────────────────────────────────
//  Color & UI Helpers
// ─────────────────────────────────────────────
Color urgencyColor(String urgency) {
  switch (urgency) {
    case 'Emergency':
      return AppColors.error;
    case 'Urgent':
      return AppColors.warning;
    default:
      return AppColors.success;
  }
}

Color urgencyBgColor(String urgency) {
  switch (urgency) {
    case 'Emergency':
      return AppColors.errorLight;
    case 'Urgent':
      return AppColors.warningLight;
    default:
      return AppColors.successLight;
  }
}

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'open':
      return AppColors.success;
    case 'closed':
      return AppColors.textLight;
    case 'urgent':
      return AppColors.warning;
    default:
      return AppColors.info;
  }
}

// ─────────────────────────────────────────────
//  SnackBar helpers
// ─────────────────────────────────────────────
void showSuccessSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
    ),
  );
}

void showErrorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
    ),
  );
}

// ─────────────────────────────────────────────
//  String helpers
// ─────────────────────────────────────────────
String capitalize(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1).toLowerCase();
}

String initials(String? name) {
  if (name == null || name.trim().isEmpty) return 'U';
  final parts = name.trim().split(' ');
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return parts[0][0].toUpperCase();
}
