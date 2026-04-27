import 'package:flutter/material.dart';

class AppColors {

  static const Color primary = Color(0xFF5A7863);
  static const Color primaryDark = Color(0xFF3B4953);
  static const Color primaryLight = Color(0xFF90AB8B);
  static const Color primaryDarkest= Color(0xFF26372E);


  static const Color secondary = Color(0xFF4ECDC4);
  static const Color secondaryDark = Color(0xFF3BB3AC);
  static const Color secondaryLight = Color(0xFF6FD9D1);


  static const Color pending = Color(0xFFFFA726);
  static const Color assigned = Color(0xFF42A5F5);
  static const Color inProgress = Color(0xFF7E57C2);
  static const Color resolved = Color(0xFF66BB6A);
  static const Color error = Color(0xFFEF5350);


  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color scaffoldBackground = Color(0xFFFAFAFA);


  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF5A7863), Color(0xFF90AB8B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF66BB6A), Color(0xFF81C784)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFFFA726), Color(0xFFFFB74D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFEF5350), Color(0xFFE57373)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );


  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return pending;
      case 'assigned':
        return assigned;
      case 'in_progress':
        return inProgress;
      case 'resolved':
        return resolved;
      default:
        return textSecondary;
    }
  }

  static Color getStatusBackgroundColor(String status) {
    return getStatusColor(status).withOpacity(0.1);
  }
}