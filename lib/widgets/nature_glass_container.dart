import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:garden_ai/core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Glass Shape Vocabulary
// ─────────────────────────────────────────────────────────────────────────────

enum GlassShapeType {
  /// Standard rounded rectangle (default)
  rounded,

  /// Asymmetric organic corners — original botanical signature
  botanical,

  /// Organic leaf silhouette — pointed crown, tapered base
  leaf,

  /// Garden arch window — flat base, graceful Moorish pointed arch
  arch,

  /// Soft four-point petal / badge shape
  petal,

  /// Faceted crystalline polygon — asymmetric gem cuts
  crystalline,
}

// ─────────────────────────────────────────────────────────────────────────────
// BotanicalGlassContainer — signature glassmorphism widget
// ─────────────────────────────────────────────────────────────────────────────

class BotanicalGlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool hasSheen;
  final bool isSelected;

  /// Backward-compat: true → GlassShapeType.botanical
  final bool useOrganicShape;

  /// New shape vocabulary; ignored when useOrganicShape is true
  final GlassShapeType shapeType;

  /// Override the accent color used for selected-state glow + border
  final Color? glowColor;

  /// Blur intensity — higher values are more frosted
  final double blurSigma;

  const BotanicalGlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.padding,
    this.hasSheen = true,
    this.isSelected = false,
    this.useOrganicShape = false,
    this.shapeType = GlassShapeType.rounded,
    this.glowColor,
    this.blurSigma = 24,
  });

  GlassShapeType get _effectiveShape =>
      useOrganicShape ? GlassShapeType.botanical : shapeType;

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? BorderRadius.circular(32);
    final accent = glowColor ?? AppColors.primary;

    // ── Inner content container ───────────────────────────────────────────
    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: _effectiveShape == GlassShapeType.rounded ? br : null,
        color: isSelected
            ? accent.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.028),
      ),
      child: Stack(
        children: [
          if (hasSheen)
            Positioned.fill(
              child: _GlassSheen(
                borderRadius:
                    _effectiveShape == GlassShapeType.rounded ? br : null,
                accentColor: accent,
              ),
            ),
          // Top inner highlight — simulates refracted light at crown
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                borderRadius: _effectiveShape == GlassShapeType.rounded
                    ? br.copyWith(
                        bottomLeft: Radius.zero,
                        bottomRight: Radius.zero,
                      )
                    : null,
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: isSelected ? 0.3 : 0.12),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );

    // ── Clipping + backdrop blur ──────────────────────────────────────────
    Widget clipped = _clipWithBackdrop(content, br);

    // ── Gradient border ───────────────────────────────────────────────────
    Widget withBorder = CustomPaint(
      foregroundPainter: _GradientBorderPainter(
        borderRadius: _effectiveShape == GlassShapeType.rounded ? br : null,
        shapeType: _effectiveShape,
        isSelected: isSelected,
        accent: accent,
      ),
      child: clipped,
    );

    // ── Selected glow shadow ──────────────────────────────────────────────
    if (!isSelected) return withBorder;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        borderRadius: _effectiveShape == GlassShapeType.rounded ? br : null,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.30),
            blurRadius: 28,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 56,
            spreadRadius: 6,
          ),
        ],
      ),
      child: withBorder,
    );
  }

  Widget _clipWithBackdrop(Widget child, BorderRadius br) {
    final filter = ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma);
    switch (_effectiveShape) {
      case GlassShapeType.botanical:
        return ClipPath(
          clipper: _BotanicalClipper(),
          child: BackdropFilter(filter: filter, child: child),
        );
      case GlassShapeType.leaf:
        return ClipPath(
          clipper: _LeafClipper(),
          child: BackdropFilter(filter: filter, child: child),
        );
      case GlassShapeType.arch:
        return ClipPath(
          clipper: _ArchClipper(),
          child: BackdropFilter(filter: filter, child: child),
        );
      case GlassShapeType.petal:
        return ClipPath(
          clipper: _PetalClipper(),
          child: BackdropFilter(filter: filter, child: child),
        );
      case GlassShapeType.crystalline:
        return ClipPath(
          clipper: _CrystallineClipper(),
          child: BackdropFilter(filter: filter, child: child),
        );
      case GlassShapeType.rounded:
        return ClipRRect(
          borderRadius: br,
          child: BackdropFilter(filter: filter, child: child),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gradient Border Painter
// ─────────────────────────────────────────────────────────────────────────────

class _GradientBorderPainter extends CustomPainter {
  final BorderRadius? borderRadius;
  final GlassShapeType shapeType;
  final bool isSelected;
  final Color accent;

  const _GradientBorderPainter({
    this.borderRadius,
    required this.shapeType,
    required this.isSelected,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 1.5 : 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isSelected
            ? [
                accent.withValues(alpha: 0.70),
                accent.withValues(alpha: 0.35),
                Colors.white.withValues(alpha: 0.08),
                Colors.transparent,
              ]
            : [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.03),
                Colors.transparent,
              ],
        stops: const [0.0, 0.35, 0.7, 1.0],
      ).createShader(rect);

    final path = _pathForShape(size);
    canvas.drawPath(path, paint);
  }

  Path _pathForShape(Size size) {
    switch (shapeType) {
      case GlassShapeType.botanical:
        return _BotanicalClipper().getClip(size);
      case GlassShapeType.leaf:
        return _LeafClipper().getClip(size);
      case GlassShapeType.arch:
        return _ArchClipper().getClip(size);
      case GlassShapeType.petal:
        return _PetalClipper().getClip(size);
      case GlassShapeType.crystalline:
        return _CrystallineClipper().getClip(size);
      case GlassShapeType.rounded:
        final br = borderRadius ?? BorderRadius.circular(32);
        return Path()
          ..addRRect(RRect.fromRectAndCorners(
            Rect.fromLTWH(0, 0, size.width, size.height),
            topLeft: br.topLeft,
            topRight: br.topRight,
            bottomLeft: br.bottomLeft,
            bottomRight: br.bottomRight,
          ));
    }
  }

  @override
  bool shouldRepaint(_GradientBorderPainter old) =>
      old.isSelected != isSelected || old.accent != accent;
}

// ─────────────────────────────────────────────────────────────────────────────
// Shape Clippers — the Garden AI shape vocabulary
// ─────────────────────────────────────────────────────────────────────────────

/// Original asymmetric organic corners — larger top-right, smaller bottom-left
class _BotanicalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    const r = 32.0;
    path.moveTo(0, r);
    path.quadraticBezierTo(0, 0, r, 0);
    path.lineTo(size.width - r * 2, 0);
    path.quadraticBezierTo(size.width, 0, size.width, r * 2);
    path.lineTo(size.width, size.height - r);
    path.quadraticBezierTo(size.width, size.height, size.width - r, size.height);
    path.lineTo(r, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - r);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

/// Organic leaf — pointed crown, symmetrically tapered sides, soft base
class _LeafClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final path = Path();
    // Pointed crown
    path.moveTo(cx, 0);
    // Right lobe
    path.cubicTo(
      size.width * 1.18, size.height * 0.08,
      size.width, size.height * 0.62,
      size.width * 0.84, size.height,
    );
    // Soft base
    path.quadraticBezierTo(cx, size.height * 1.06, size.width * 0.16, size.height);
    // Left lobe
    path.cubicTo(
      0, size.height * 0.62,
      -size.width * 0.18, size.height * 0.08,
      cx, 0,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

/// Garden arch window — flat squared base, graceful pointed Moorish arch crown
class _ArchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final archY = size.height * 0.50;
    const base = 14.0;

    final path = Path();
    // Start bottom-left
    path.moveTo(base, size.height);
    // Left side going up to arch start
    path.lineTo(0, archY);
    // Left arch shoulder — cubic for smooth pointed crown
    path.cubicTo(
      0, archY * 0.28,
      cx * 0.38, 0,
      cx, 0,
    );
    // Right arch shoulder
    path.cubicTo(
      cx + cx * 0.62, 0,
      size.width, archY * 0.28,
      size.width, archY,
    );
    // Right side going down
    path.lineTo(size.width, size.height - base);
    path.quadraticBezierTo(size.width, size.height, size.width - base, size.height);
    // Base
    path.lineTo(base, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - base);
    path.moveTo(base, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

/// Four-point soft petal / organic badge — rounded diamond
class _PetalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const t = 0.42; // tension: controls how pointed vs. rounded

    final path = Path();
    path.moveTo(cx, 0);
    // Top → right
    path.cubicTo(cx + size.width * t, 0, size.width, cy - size.height * t, size.width, cy);
    // Right → bottom
    path.cubicTo(size.width, cy + size.height * t, cx + size.width * t, size.height, cx, size.height);
    // Bottom → left
    path.cubicTo(cx - size.width * t, size.height, 0, cy + size.height * t, 0, cy);
    // Left → top
    path.cubicTo(0, cy - size.height * t, cx - size.width * t, 0, cx, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

/// Asymmetric crystalline polygon — 8-facet gem with organic offset
class _CrystallineClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    // 8 vertices with intentional asymmetry for botanical feel
    path.moveTo(w * 0.28, 0);
    path.lineTo(w * 0.74, 0);
    path.lineTo(w, h * 0.20);
    path.lineTo(w, h * 0.76);
    path.lineTo(w * 0.72, h);
    path.lineTo(w * 0.26, h);
    path.lineTo(0, h * 0.82);
    path.lineTo(0, h * 0.22);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Glass Sheen — animated light refraction sweep
// ─────────────────────────────────────────────────────────────────────────────

class _GlassSheen extends StatefulWidget {
  final BorderRadius? borderRadius;
  final Color accentColor;

  const _GlassSheen({this.borderRadius, required this.accentColor});

  @override
  State<_GlassSheen> createState() => _GlassSheenState();
}

class _GlassSheenState extends State<_GlassSheen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        // Pause at ends for a "dwell" effect rather than a constant sweep
        final sweep = math.sin(t * math.pi);
        return Container(
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-2.8 + (sweep * 5.6), -1.6),
              end: Alignment(-1.8 + (sweep * 5.6), 1.6),
              colors: [
                Colors.white.withValues(alpha: 0.0),
                Colors.white.withValues(alpha: 0.032),
                widget.accentColor.withValues(alpha: 0.018),
                Colors.white.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.38, 0.62, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Backward-Compatibility Aliases
// ─────────────────────────────────────────────────────────────────────────────

typedef AquaGlassContainer = BotanicalGlassContainer;
typedef ZenGlassContainer = BotanicalGlassContainer;
typedef CyberGlassContainer = BotanicalGlassContainer;
typedef FrostedTileContainer = BotanicalGlassContainer;
typedef VelvetGlassContainer = BotanicalGlassContainer;
