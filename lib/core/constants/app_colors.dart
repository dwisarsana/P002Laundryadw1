import 'package:flutter/material.dart';

class AppColors {
  // ═══════ LAUNDRY AI — Fresh Linen Palette ═══════
  // A clean, high-contrast light theme with fresh aqua and crisp whites.

  // Core Accents
  static const Color primary = Color(0xFF00B4D8); // Fresh Aqua
  static const Color accent = Color(0xFF0077B6); // Deep Ocean
  static const Color gold = Color(0xFFFFB703); // Warm Sun

  // Crisp Light Neutrals
  static const Color background = Color(0xFFF8F9FA); // Clean White
  static const Color backgroundDark = Color(0xFFE9ECEF); // Light Gray
  static const Color backgroundLight = Color(0xFFFFFFFF); // Pure White

  static const Color surface = Color(0xFFFFFFFF); // White Pane
  static const Color surfaceGlass = Color(0x1A00B4D8); // Frosted Aqua Glass

  // Premium Typography (High Contrast for Light Theme)
  static const Color textMain = Color(0xFF212529); // Deep Charcoal
  static const Color textSecondary = Color(0xFF495057); // Slate Gray
  static const Color textMuted = Color(0xFF6C757D); // Soft Gray

  // Semantic Aliases
  static const Color crystalAquaBlue = primary;
  static const Color sunlightGold = gold;
  static const Color sandGlow = accent;
  static const Color textDark = Color(0xFF212529);
  static const Color textLight = Colors.white;

  // Modern Gradients
  static const LinearGradient auroraGradient = LinearGradient(
    colors: [Color(0xFF00B4D8), Color(0xFF90E0EF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    colors: [Color(0xFFF8F9FA), Color(0xFFE9ECEF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x3300B4D8), Color(0x0A00B4D8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF00B4D8), Color(0xFF0077B6), Color(0xFFFFB703)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Colors
  static const Color success = Color(0xFF2A9D8F);
  static const Color warning = Color(0xFFFFB703);
  static const Color error = Color(0xFFE63946);
}
