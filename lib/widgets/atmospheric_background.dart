import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';

/// AtmosphericBackground — layered nebula + grid ambiance
class AtmosphericBackground extends StatelessWidget {
  const AtmosphericBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base deep obsidian
        const ColoredBox(color: AppColors.background),

        // Nebula 1 — top right — neon chlorophyll
        Positioned(
          top: -200,
          right: -150,
          child: Container(
            width: 600,
            height: 600,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.14),
                  AppColors.primary.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.28, 1.28),
                duration: 10.seconds,
                curve: Curves.easeInOutSine,
              )
              .move(
                begin: Offset.zero,
                end: const Offset(-80, 100),
                duration: 15.seconds,
                curve: Curves.easeInOutSine,
              ),
        ),

        // Nebula 2 — bottom left — flora purple
        Positioned(
          bottom: -150,
          left: -150,
          child: Container(
            width: 700,
            height: 700,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.10),
                  AppColors.accent.withValues(alpha: 0.03),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.50, 1.0],
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.20, 1.20),
                duration: 12.seconds,
                curve: Curves.easeInOutSine,
              )
              .move(
                begin: Offset.zero,
                end: const Offset(100, -80),
                duration: 18.seconds,
                curve: Curves.easeInOutSine,
              ),
        ),

        // Nebula 3 — centre — gold whisper (very subtle depth)
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.03),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.2, 1.2),
                  duration: 20.seconds,
                  curve: Curves.easeInOutSine,
                ),
          ),
        ),

        // Subtle dot-grid overlay (no network dependency)
        Opacity(
          opacity: 0.03,
          child: CustomPaint(
            size: Size.infinite,
            painter: _DotGridPainter(),
          ),
        ),

        // Top gradient wash — hint of primary at crown
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withValues(alpha: 0.04),
                Colors.transparent,
              ],
              stops: const [0.0, 0.45],
            ),
          ),
        ),
      ],
    );
  }
}

/// A subtle repeating dot-grid — pure local paint, no network required
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 44.0;
    const radius = 0.9;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final cols = (size.width / spacing).ceil();
    final rows = (size.height / spacing).ceil();

    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final x = c * spacing;
        final y = r * spacing;
        // Vary opacity slightly with a sine pattern for organic feel
        final wave = 0.6 +
            0.4 * math.sin((c + r) * 0.42) * math.cos((c - r) * 0.38);
        canvas.drawCircle(
          Offset(x, y),
          radius * wave,
          paint..color = Colors.white.withValues(alpha: wave),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => false;
}
