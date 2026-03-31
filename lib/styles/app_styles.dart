import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF1976D2);
  static const Color lightBlue = Color(0xFF42A5F5);
  static const Color backgroundGradientStart = Color(0xFFE3F2FD);
  static const Color backgroundGradientEnd = Color(0xFFBBDEFB);
  static const Color white = Colors.white;
  static const Color inputBackground = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF757575);
  static const Color shadowBlue = Color(0x1A1976D2); // Azul com 10% opacidade
  
  // Cores Semânticas
  static const Color success = Color(0xFF4CAF50); // Verde
  static const Color warning = Color(0xFFFF9800); // Laranja
  static const Color error = Color(0xFFF44336);   // Vermelho
  static const Color info = Color(0xFF9E9E9E);    // Cinza
}

class AppGradients {
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      AppColors.backgroundGradientStart,
      AppColors.backgroundGradientEnd,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppShadows {
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.blue.withValues(alpha: 0.1),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
  
  static List<BoxShadow> get iconShadow => [
        BoxShadow(
          color: Colors.blue.withValues(alpha: 0.2),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

class AppTextStyles {
  static TextStyle get title => GoogleFonts.nunito(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.primaryBlue,
  );

  static TextStyle get subtitle => GoogleFonts.nunito(
    fontSize: 16,
    color: AppColors.textSecondary,
  );

  static TextStyle get buttonText => GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static TextStyle get linkText => GoogleFonts.nunito(
    fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue,
  );

  static TextStyle get bodyText => GoogleFonts.nunito(
    color: AppColors.textSecondary,
    fontSize: 16,
  );
}

class AppDecorations {
  static BoxDecoration get iconContainer => BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        boxShadow: AppShadows.iconShadow,
      );

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.cardShadow,
      );

  static InputDecoration inputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.primaryBlue),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: AppColors.inputBackground,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1,
        ),
      ),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
    );
  }

  static ButtonStyle get primaryButton => ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      );
}