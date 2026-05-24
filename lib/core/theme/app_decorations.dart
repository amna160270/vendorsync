import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Shared visual tokens — 8px grid, Inter, premium fintech styling.
class AppDecorations {
  AppDecorations._();

  static const Duration anim = Duration(milliseconds: 300);
  static const Curve animCurve = Curves.easeOutCubic;

  static const double cardRadius = 16;
  static const double buttonRadius = 14;
  static const double buttonHeight = 52;

  static const Color cardBorder = Color(0xFFE2E8F0);

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static BoxDecoration card({
    Color? color,
    double radius = cardRadius,
    bool glass = false,
  }) {
    if (glass) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      );
    }
    return BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: cardBorder, width: 0.5),
      boxShadow: cardShadow,
    );
  }

  static BoxDecoration glassCard({double radius = 20}) => BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      );

  static BoxDecoration darkHeroGradient = BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
    ),
    border: Border.all(
      color: AppColors.primary.withValues(alpha: 0.35),
      width: 0.5,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.12),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration glassStat = BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    color: Colors.white.withValues(alpha: 0.12),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.18),
      width: 0.5,
    ),
  );

  static InputDecoration searchField({String? hint}) => InputDecoration(
        hintText: hint ?? 'Search...',
        hintStyle: GoogleFonts.inter(color: AppColors.mutedText, fontSize: 15),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      );

  static ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    minimumSize: const Size(double.infinity, buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
  );

  static ButtonStyle secondaryButton = OutlinedButton.styleFrom(
    foregroundColor: AppColors.darkText,
    minimumSize: const Size(double.infinity, buttonHeight),
    side: const BorderSide(color: cardBorder, width: 0.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
