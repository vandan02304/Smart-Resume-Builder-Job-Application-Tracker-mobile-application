import 'package:flutter/material.dart';

class AppColors {
  // Primary palette - Deep Indigo
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryContainer = Color(0xFFE0E7FF);

  // Secondary palette - Teal
  static const Color secondary = Color(0xFF14B8A6);
  static const Color secondaryLight = Color(0xFF2DD4BF);
  static const Color secondaryDark = Color(0xFF0D9488);

  // Accent - Amber
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFBBF24);

  // Surface colors - Light
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF1F5F9);

  // Surface colors - Dark
  static const Color surfaceDark = Color(0xFF1E1E2E);
  static const Color cardDark = Color(0xFF2A2A3C);
  static const Color backgroundDark = Color(0xFF11111B);

  // Text colors
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Status colors
  static const Color statusApplied = Color(0xFF3B82F6);
  static const Color statusShortlisted = Color(0xFFF59E0B);
  static const Color statusInterview = Color(0xFF8B5CF6);
  static const Color statusRejected = Color(0xFFEF4444);
  static const Color statusSelected = Color(0xFF10B981);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dashboardGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFF43F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
        return statusApplied;
      case 'shortlisted':
        return statusShortlisted;
      case 'interview scheduled':
        return statusInterview;
      case 'rejected':
        return statusRejected;
      case 'selected':
        return statusSelected;
      default:
        return statusApplied;
    }
  }

  static IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
        return Icons.send_rounded;
      case 'shortlisted':
        return Icons.star_rounded;
      case 'interview scheduled':
        return Icons.event_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'selected':
        return Icons.check_circle_rounded;
      default:
        return Icons.circle;
    }
  }
}
