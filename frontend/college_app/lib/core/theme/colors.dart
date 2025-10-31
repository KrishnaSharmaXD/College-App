import 'package:flutter/material.dart';

class AppColors {
  // Brand identity - GOLD IS KING! 🏆💛
  static const Color collegeRed = Color(0xFFD32F2F);
  static const Color oakGreen = Color(0xFF2E7D32);
  static const Color premiumGold = Color(0xFFFFC107);

  // Vibrant GOLD & AMBER PALETTE! 🏆✨
  static const Color gold = Color(0xFFFFB300); // Main gold
  static const Color amber = Color(0xFFFFA000); // Rich amber
  static const Color lightGold = Color(0xFFFFCA28); // Light gold
  static const Color deepGold = Color(0xFFFF8F00); // Deep gold
  static const Color bronze = Color(0xFFE65100); // Bronze accent
  static const Color champagne = Color(0xFFFFF8DC); // Light champagne

  // Complementary colors
  static const Color purple = Color(0xFF8B5CF6); // Royal purple
  static const Color aqua = Color(0xFF34D399); // Keep aqua for contrast

  // Legacy colors (pointing to GOLD now!)
  static const Color indigo = Color.fromARGB(255, 50, 11, 190); // Now GOLD!
  static const Color blue = Color(0xFF3B82F6); // Keep blue for info
  static const Color pink = Color.fromARGB(255, 246, 59, 246);

  // Neutrals & surfaces
  static const Color background = Color(0xFFF8FAFC); // Light BG
  static const Color backgroundDark = Color(0xFF18181B); // Dark BG
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF23232A);
  static const Color border = Color(0xFFE5E7EB);

  // Text
  static const Color textMain = Color(0xFF18181B);
  static const Color textLight = Color(0xFFFAFAFA);
  static const Color textAccent = gold; // Gold accent!
  static const Color textSecondary = Color(0xFF757575);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // GOLD GRADIENTS! 🏆✨
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gold, amber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient luxuryGradient = LinearGradient(
    colors: [lightGold, gold, deepGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x44FFFFFF), Color(0x11FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ✅ FIXED: Clean, subtle background gradient (not gold!)
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFFF5F7FA), // Soft white-blue
      Color(0xFFE8EAF6), // Light indigo
      Color(0xFFF3E5F5), // Light purple tint
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Sunburst gradient for special effects ☀️
  static const LinearGradient sunburstGradient = LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFFB300), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Royal gradient (gold + purple)
  static const LinearGradient royalGradient = LinearGradient(
    colors: [Color(0xFFFFB300), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ------- PRIMARY GETTER - NOW GOLD! 🏆 -------
  static Color get primary => gold;
}
