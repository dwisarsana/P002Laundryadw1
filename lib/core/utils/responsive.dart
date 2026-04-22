import 'package:flutter/material.dart';

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  // ─── Phone tiers ───────────────────────────────────────────────────────────

  /// iPhone SE / mini (≤ 375px)
  static bool isSmallPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= 375;

  /// Standard phone (375–428px)
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  /// Plus / Pro Max (> 428px, < 600px)
  static bool isLargePhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width > 428 &&
      MediaQuery.sizeOf(context).width < 600;

  // ─── Tablet tiers ─────────────────────────────────────────────────────────

  /// iPad mini / iPad Air (600–1100px)
  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600 &&
      MediaQuery.sizeOf(context).width < 1100;

  /// iPad Pro / desktop (≥ 1100px)
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1100;

  /// True for any iPad/tablet-sized screen
  static bool isTabletOrLarger(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;

  // ─── Adaptive value helpers ────────────────────────────────────────────────

  /// Returns a value scaled for the current screen size category.
  ///
  /// [se] — iPhone SE / mini (≤ 375)
  /// [phone] — standard phone (376–428)
  /// [large] — Plus / Max (429–599) — falls back to [phone] if omitted
  /// [tablet] — iPad (600–1099) — falls back to [large]??[phone] if omitted
  /// [desktop] — iPad Pro / desktop (≥ 1100) — falls back to [tablet] if omitted
  static T adaptiveValue<T>(
    BuildContext context, {
    required T se,
    required T phone,
    T? large,
    T? tablet,
    T? desktop,
  }) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 1100) return desktop ?? tablet ?? large ?? phone;
    if (w >= 600) return tablet ?? large ?? phone;
    if (w > 428) return large ?? phone;
    if (w <= 375) return se;
    return phone;
  }

  /// Returns a font-scale multiplier: 0.88 on SE, 1.0 on standard, 1.05 on tablet.
  static double fontScale(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w <= 375) return 0.88;
    if (w >= 600) return 1.05;
    return 1.0;
  }

  /// Horizontal page padding — tighter on SE, more air on iPad.
  static double horizontalPadding(BuildContext context) =>
      adaptiveValue(context, se: 16.0, phone: 24.0, large: 28.0, tablet: 40.0, desktop: 48.0);

  /// Hero image / card height.
  static double heroHeight(BuildContext context) =>
      adaptiveValue(context, se: 280.0, phone: 380.0, large: 440.0, tablet: 520.0, desktop: 560.0);

  /// Style carousel card width.
  static double styleCardWidth(BuildContext context) =>
      adaptiveValue(context, se: 160.0, phone: 200.0, large: 220.0, tablet: 260.0, desktop: 280.0);

  /// Style carousel height.
  static double styleCarouselHeight(BuildContext context) =>
      adaptiveValue(context, se: 220.0, phone: 280.0, large: 300.0, tablet: 340.0, desktop: 360.0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1100) {
          return desktop;
        } else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}
