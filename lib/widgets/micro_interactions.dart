import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MagicPressWrapper
// Spring-physics press with scale + subtle brightness, plus haptic feedback.
// Wrap any widget to give it premium tactile feel.
// ─────────────────────────────────────────────────────────────────────────────

class MagicPressWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressScale;
  final HapticFeedbackType haptic;

  const MagicPressWrapper({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressScale = 0.95,
    this.haptic = HapticFeedbackType.light,
  });

  @override
  State<MagicPressWrapper> createState() => _MagicPressWrapperState();
}

enum HapticFeedbackType { none, light, medium, heavy }

class _MagicPressWrapperState extends State<MagicPressWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 360),
    );
    _scale = Tween<double>(begin: 1.0, end: widget.pressScale).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: Curves.easeOut,
        reverseCurve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _triggerHaptic() {
    switch (widget.haptic) {
      case HapticFeedbackType.light:
        HapticFeedback.lightImpact();
      case HapticFeedbackType.medium:
        HapticFeedback.mediumImpact();
      case HapticFeedbackType.heavy:
        HapticFeedback.heavyImpact();
      case HapticFeedbackType.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _triggerHaptic();
        _ctrl.forward();
      },
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BreathingGlow
// Continuous pulsing glow that radiates organic light around any widget.
// Perfect for CTA buttons and active states.
// ─────────────────────────────────────────────────────────────────────────────

class BreathingGlow extends StatefulWidget {
  final Widget child;
  final Color color;
  final double radius;
  final double minOpacity;
  final double maxOpacity;
  final Duration period;
  final BorderRadius? borderRadius;

  const BreathingGlow({
    super.key,
    required this.child,
    this.color = AppColors.primary,
    this.radius = 24,
    this.minOpacity = 0.15,
    this.maxOpacity = 0.45,
    this.period = const Duration(seconds: 2),
    this.borderRadius,
  });

  @override
  State<BreathingGlow> createState() => _BreathingGlowState();
}

class _BreathingGlowState extends State<BreathingGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.period)
      ..repeat(reverse: true);
    _opacity = Tween<double>(begin: widget.minOpacity, end: widget.maxOpacity)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: _opacity.value),
              blurRadius: widget.radius,
              spreadRadius: 0,
            ),
            BoxShadow(
              color: widget.color.withValues(alpha: _opacity.value * 0.4),
              blurRadius: widget.radius * 2.2,
              spreadRadius: 4,
            ),
          ],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SparkBurst
// On-tap particle burst — 8 sparks radiate outward and fade.
// Overlay this on any tappable widget for "magic touch" feedback.
// ─────────────────────────────────────────────────────────────────────────────

class SparkBurst extends StatefulWidget {
  final Widget child;
  final Color sparkColor;
  final VoidCallback? onTap;

  const SparkBurst({
    super.key,
    required this.child,
    this.sparkColor = AppColors.primary,
    this.onTap,
  });

  @override
  State<SparkBurst> createState() => _SparkBurstState();
}

class _SparkBurstState extends State<SparkBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  Offset _tapPosition = Offset.zero;
  bool _burst = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        setState(() => _burst = false);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails d) {
    setState(() {
      _tapPosition = d.localPosition;
      _burst = true;
    });
    _ctrl.forward(from: 0);
    HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_burst)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SparkPainter(
                    progress: _ctrl,
                    position: _tapPosition,
                    color: widget.sparkColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final Animation<double> progress;
  final Offset position;
  final Color color;

  _SparkPainter({
    required this.progress,
    required this.position,
    required this.color,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final paint = Paint()..style = PaintingStyle.fill;
    const count = 8;
    const maxRadius = 28.0;
    final sparkSize = (1.0 - t) * 3.5;

    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi;
      final dist = t * maxRadius * (0.7 + 0.3 * math.sin(i.toDouble()));
      final dx = position.dx + math.cos(angle) * dist;
      final dy = position.dy + math.sin(angle) * dist;
      final alpha = (1.0 - t) * 0.9;
      paint.color = color.withValues(alpha: alpha.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(dx, dy), sparkSize.clamp(0.5, 4.0), paint);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.progress != progress || old.position != position;
}

// ─────────────────────────────────────────────────────────────────────────────
// IslandNavBar
// The floating island navigation bar — glass pill with 4 items.
// Home, Archive, Studio (elevated CTA), Settings.
// ─────────────────────────────────────────────────────────────────────────────

class IslandNavBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onStudioTap;

  const IslandNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onStudioTap,
  });

  @override
  State<IslandNavBar> createState() => _IslandNavBarState();
}

class _IslandNavBarState extends State<IslandNavBar>
    with TickerProviderStateMixin {
  late AnimationController _studioCtrl;
  late AnimationController _indicatorCtrl;
  late Animation<double> _studioScale;
  late Animation<double> _indicatorSlide;

  int _prevIndex = 0;

  @override
  void initState() {
    super.initState();
    _studioCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    
    _studioScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _studioCtrl, curve: Curves.easeInOutSine),
    );

    _indicatorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _indicatorSlide = Tween<double>(
      begin: widget.selectedIndex.toDouble(),
      end: widget.selectedIndex.toDouble(),
    ).animate(CurvedAnimation(
      parent: _indicatorCtrl,
      curve: Curves.easeOutQuart,
    ));
    
    _prevIndex = widget.selectedIndex;
  }

  @override
  void didUpdateWidget(IslandNavBar old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) {
      _indicatorCtrl.forward(from: 0);
      _prevIndex = old.selectedIndex;
    }
  }

  @override
  void dispose() {
    _studioCtrl.dispose();
    _indicatorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomPad),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // ── Glass pill ─────────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  height: 76,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    color: Colors.white.withValues(alpha: 0.04),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = constraints.maxWidth / 4;
                      
                      // Calculate indicator position
                      // Index map: 0->0, 1->1, 2->3 (because index 2 is Settings, and index 2 slot is empty)
                      double getTargetIdx(int i) => i == 2 ? 3 : i.toDouble();
                      final currentTarget = getTargetIdx(widget.selectedIndex);
                      
                      return Stack(
                        children: [
                          // ── Sliding Indicator Pill ──
                          AnimatedBuilder(
                            animation: _indicatorCtrl,
                            builder: (context, child) {
                              final slideVal = Tween<double>(
                                begin: getTargetIdx(_prevIndex),
                                end: currentTarget,
                              ).animate(CurvedAnimation(
                                parent: _indicatorCtrl,
                                curve: Curves.easeOutExpo,
                              )).value;

                              return Positioned(
                                left: slideVal * itemWidth + 8,
                                top: 8,
                                child: Container(
                                  width: itemWidth - 16,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.primary.withValues(alpha: 0.15),
                                        AppColors.primary.withValues(alpha: 0.03),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          
                          // ── Navigation Items ──
                          Row(
                            children: [
                              _NavItem(
                                index: 0,
                                icon: Icons.home_rounded,
                                label: 'Space',
                                selected: widget.selectedIndex == 0,
                                onTap: () => widget.onItemSelected(0),
                              ),
                              _NavItem(
                                index: 1,
                                icon: Icons.folder_copy_rounded,
                                label: 'Archive',
                                selected: widget.selectedIndex == 1,
                                onTap: () => widget.onItemSelected(1),
                              ),
                              // Studio placeholder space
                              const Expanded(child: SizedBox()),
                              _NavItem(
                                index: 2,
                                icon: Icons.settings_rounded,
                                label: 'Studio',
                                selected: widget.selectedIndex == 2,
                                onTap: () => widget.onItemSelected(2),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            // ── Floating Studio button (center, elevated) ──────────────
            Positioned(
              top: -24,
              child: MagicPressWrapper(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onStudioTap();
                },
                pressScale: 0.88,
                haptic: HapticFeedbackType.none,
                child: AnimatedBuilder(
                  animation: _studioScale,
                  builder: (_, child) => Transform.scale(
                    scale: _studioScale.value,
                    child: child,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glow Orbit
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 30,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF00FF88),
                              Color(0xFF00D8FF),
                              Color(0xFF00FF88),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.black,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutQuart,
              padding: const EdgeInsets.all(10),
              child: Icon(
                icon,
                size: selected ? 22 : 20,
                color: selected ? Colors.white : Colors.white.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 8,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                color: selected ? Colors.white : Colors.white.withValues(alpha: 0.25),
                letterSpacing: 1.2,
              ),
              child: Text(label.toUpperCase()),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FloatingGlassCard
// A glass card with a subtle tinted gradient, perfect for feature tiles.
// ─────────────────────────────────────────────────────────────────────────────

class FloatingGlassCard extends StatelessWidget {
  final Widget child;
  final Color tint;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const FloatingGlassCard({
    super.key,
    required this.child,
    this.tint = AppColors.primary,
    this.borderRadius = 24,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            border: Border.all(
              color: tint.withValues(alpha: 0.20),
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return card;

    return MagicPressWrapper(
      onTap: onTap,
      child: card,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PulsingDot
// A small animated status dot — breathing opacity + scale.
// ─────────────────────────────────────────────────────────────────────────────

class PulsingDot extends StatefulWidget {
  final Color color;
  final double size;

  const PulsingDot({super.key, this.color = AppColors.primary, this.size = 8});

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) => Container(
        width: widget.size * _scale.value,
        height: widget.size * _scale.value,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: (1.0 - _scale.value) + 0.2),
              blurRadius: widget.size * 1.5,
            ),
          ],
        ),
      ),
    );
  }
}
