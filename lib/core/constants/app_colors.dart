import 'package:flutter/material.dart';

class AppColors {
  // ═══════ GARDEN AI — Obsidian Forest Palette ═══════
  // A high-end, premium dark theme with vibrant neon organic accents.

  // Core Accents
  static const Color primary = Color(0xFF00FF88); // Neon Chlorophyll
  static const Color accent = Color(0xFFD400FF); // Flora Purple
  static const Color gold = Color(0xFFFFCB00); // Sun Glow

  // Deep Obsidian Neutrals
  static const Color background = Color(0xFF0A0C0B); // Midnight Forest
  static const Color backgroundDark = Color(0xFF050605);
  static const Color backgroundLight = Color(0xFF121614);

  static const Color surface = Color(0xFF1A1F1C); // Obsidian Pane
  static const Color surfaceGlass = Color(0x1A00FF88); // Frosted Neon Glass

  // Premium Typography
  static const Color textMain = Color(0xFFFFFFFF); // Pure Brilliance
  static const Color textSecondary = Color(0xFFA0AEC0); // Slate Mist
  static const Color textMuted = Color(0xFF4A5568); // Charcoal Shadow

  // Semantic Aliases
  static const Color crystalAquaBlue = primary;
  static const Color sunlightGold = gold;
  static const Color sandGlow = accent;
  static const Color textDark = Color(0xFF050605);
  static const Color textLight = Colors.white;

  // Modern Gradients
  static const LinearGradient auroraGradient = LinearGradient(
    colors: [Color(0xFF00FF88), Color(0xFF00D1FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    colors: [Color(0xFF121614), Color(0xFF0A0C0B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x3300FF88), Color(0x0A00FF88)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF00FF88), Color(0xFFD400FF), Color(0xFFFFCB00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Colors
  static const Color success = Color(0xFF00FF88);
  static const Color warning = Color(0xFFFFCB00);
  static const Color error = Color(0xFFFF3B3B);
}
