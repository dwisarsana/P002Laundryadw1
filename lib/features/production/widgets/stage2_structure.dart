import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';
import 'package:laundry_ai/mock/mock_laundry_styles.dart';
import 'package:laundry_ai/widgets/glass_container.dart';

class Stage2Structure extends StatefulWidget {
  final Function(LaundryStyle) onSelect;
  const Stage2Structure({super.key, required this.onSelect});

  @override
  State<Stage2Structure> createState() => _Stage2StructureState();
}

class _Stage2StructureState extends State<Stage2Structure> {
  late PageController _pageController;
  double _currentPageValue = 0;

  final List<LaundryFeature> _laundryFeatures = [
    const LaundryFeature(Icons.nature_rounded, "Natural Balance"),
    const LaundryFeature(Icons.auto_awesome_rounded, "AI Optimized"),
    const LaundryFeature(Icons.grid_view_rounded, "Spatial Fit"),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.8)
      ..addListener(() {
        setState(() {
          _currentPageValue = _pageController.page ?? 0;
        });
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Local Style-Specific Atmosphere
        _buildStyleBackdrop(),
        
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "ARTISAN\nSTRUCTURE",
                    style: TextStyle(
                      color: AppColors.textMain,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Bricolage Grotesque',
                      height: 1.0,
                      letterSpacing: -1,
                    ),
                  ).animate().fadeIn(duration: 800.ms).moveX(begin: -20, end: 0, curve: Curves.easeOutBack),
                  const SizedBox(height: 12),
                  Text(
                    "Select the geometric DNA of your laundry.",
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1,
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Main Carousel Focus
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: mockLaundryStyles.length,
                itemBuilder: (context, index) {
                  final style = mockLaundryStyles[index];
                  final difference = index - _currentPageValue;
                  final scale = 1.0 - (difference.abs() * 0.1).clamp(0.0, 0.1);
                  final opacity = 1.0 - (difference.abs() * 0.5).clamp(0.0, 0.6);

                  return Transform.scale(
                    scale: scale,
                    child: Opacity(
                      opacity: opacity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            widget.onSelect(style);
                          },
                          child: _buildLaundryCard(style, index),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Minimalist Pagination Orb
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(mockLaundryStyles.length, (index) {
                    final isCurrent = (index - _currentPageValue).abs() < 0.5;
                    return AnimatedContainer(
                      duration: 300.ms,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: isCurrent ? 30 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: isCurrent ? AppColors.primary : Colors.white24,
                      ),
                    ).animate(target: isCurrent ? 1 : 0).shimmer(duration: 2.seconds);
                  }),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStyleBackdrop() {
    final currentStyle = mockLaundryStyles[_currentPageValue.round().clamp(0, mockLaundryStyles.length - 1)];
    return Positioned.fill(
      child: AnimatedSwitcher(
        duration: 800.ms,
        child: Container(
          key: ValueKey(currentStyle.id),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(currentStyle.imageUrl),
              fit: BoxFit.cover,
              opacity: 0.15,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black, Colors.black.withValues(alpha: 0.4), Colors.black],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLaundryCard(LaundryStyle style, int index) {
    final cardColors = [
      const Color(0xFF0EA5E9),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF6366F1),
    ];
    final color = cardColors[index % cardColors.length];

    return LaundryGlassContainer(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  child: Image.asset(
                    style.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => Container(
                      color: Colors.white10,
                      child: const Icon(
                        Icons.palette_rounded,
                        color: Colors.white24,
                        size: 48,
                      ),
                    ),
                  ),
                ),
                // Gradient Overlays
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      style.name.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.description,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    children: _laundryFeatures.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          entry.value.icon,
                          size: 16,
                          color: AppColors.primary.withValues(alpha: 0.6),
                        ),
                      ).animate().fadeIn(delay: (400 + entry.key * 100).ms).scale();
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "SELECT STYLE",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LaundryFeature {
  final IconData icon;
  final String label;
  const LaundryFeature(this.icon, this.label);
}
