import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';
import 'package:laundry_ai/core/utils/responsive.dart';
import 'package:laundry_ai/features/production/production_flow.dart';
import 'package:laundry_ai/features/history/history_screen.dart';
import 'package:laundry_ai/features/settings/settings_screen.dart';
import 'package:laundry_ai/mock/mock_laundry_styles.dart';
import 'package:laundry_ai/widgets/glass_container.dart';
import 'package:laundry_ai/widgets/atmospheric_background.dart';
import 'package:laundry_ai/widgets/infinity_comparison_slider.dart';
import 'package:laundry_ai/widgets/micro_interactions.dart';
import 'package:laundry_ai/src/constant.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _backgroundController;

  // 0 = Home, 1 = Archive, 2 = Settings
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    super.dispose();
  }

  void _navigateToProduction() {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, _) => const ProductionFlow(),
      transitionsBuilder: (context, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: 1.seconds,
    ));
  }

  void _navigateToHistory() {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, _) => const HistoryScreen(),
      transitionsBuilder: (context, anim, _, child) => SlideTransition(
        position: anim.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    ));
  }

  void _navigateToSettings() {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, _) => const SettingsScreen(),
      transitionsBuilder: (context, anim, _, child) => SlideTransition(
        position: anim.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    ));
  }

  void _handleNavTap(int index) {
    setState(() => _selectedNavIndex = index);
    HapticFeedback.selectionClick();
    switch (index) {
      case 1:
        _navigateToHistory();
      case 2:
        _navigateToSettings();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Responsive(
      mobile: _buildMobileLayout(context),
      tablet: _buildDesktopLayout(context),
      desktop: _buildDesktopLayout(context),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Mobile layout
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                SliverToBoxAdapter(child: _buildHeroBanner(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    context,
                    "Nature Studio",
                    "AI design presets",
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
                SliverToBoxAdapter(child: _buildStyleCarousel(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
                SliverToBoxAdapter(child: _buildSecondaryActions(context)),
                // Bottom padding to clear the floating island nav
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120 + MediaQuery.of(context).padding.bottom,
                  ),
                ),
              ],
            ),
          ),

          // Floating island navigation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IslandNavBar(
              selectedIndex: _selectedNavIndex,
              onItemSelected: _handleNavTap,
              onStudioTap: _navigateToProduction,
            )
                .animate()
                .fadeIn(delay: 1200.ms)
                .moveY(
                    begin: 80,
                    end: 0,
                    curve: Curves.easeOutBack,
                    duration: 700.ms),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Desktop / iPad layout — side navigation rail
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildDesktopLayout(BuildContext context) {
    final isLargeTablet = MediaQuery.sizeOf(context).width >= 1024;
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          Row(
            children: [
              _buildSideNavigation(context),
              Expanded(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.all(hPad),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildHeader(context)
                              .animate()
                              .fadeIn(duration: 600.ms),
                          const SizedBox(height: 30),
                          if (isLargeTablet)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildHeroBanner(context),
                                ),
                                const SizedBox(width: 30),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    children: [
                                      _buildSectionHeader(context,
                                              "Quick Actions", "Studio")
                                          .animate()
                                          .fadeIn(delay: 400.ms)
                                          .slideX(begin: 0.1, end: 0),
                                      const SizedBox(height: 20),
                                      _buildSecondaryActions(context)
                                          .animate()
                                          .fadeIn(delay: 600.ms)
                                          .slideY(begin: 0.1, end: 0),
                                    ],
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(delay: 200.ms).slideY(
                                begin: 0.05, end: 0)
                          else
                            _buildHeroBanner(context)
                                .animate()
                                .fadeIn(delay: 200.ms),
                          const SizedBox(height: 40),
                          _buildSectionHeader(context, "Style Library",
                                  "The design foundation")
                              .animate()
                              .fadeIn(delay: 800.ms)
                              .slideX(begin: -0.1, end: 0),
                          const SizedBox(height: 20),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cardH =
                                  Responsive.styleCarouselHeight(context);
                              return SizedBox(
                                height: cardH,
                                child: _buildStyleCarousel(context),
                              );
                            },
                          )
                              .animate()
                              .fadeIn(delay: 1000.ms)
                              .scale(
                                  begin: const Offset(0.98, 0.98),
                                  duration: 600.ms),
                          if (!isLargeTablet) ...[
                            const SizedBox(height: 40),
                            _buildSecondaryActions(context)
                                .animate()
                                .fadeIn(delay: 1100.ms),
                          ],
                          const SizedBox(height: 40),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Side navigation rail (tablet/desktop)
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSideNavigation(BuildContext context) {
    final isLargeTablet = MediaQuery.sizeOf(context).width >= 1024;
    final railWidth = isLargeTablet ? 100.0 : 80.0;

    return Container(
      width: railWidth,
      height: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 40, 0, 40),
      child: LaundryGlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
        borderRadius: BorderRadius.circular(36),
        child: Column(
          children: [
            // Logo mark
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00FF88), Color(0xFF00D8FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Colors.black, size: 20),
            ),
            const Spacer(),
            _buildSideNavItem(Icons.home_rounded, true, () {}),
            const SizedBox(height: 8),
            _buildSideNavItem(
                Icons.folder_copy_rounded, false, _navigateToHistory),
            const SizedBox(height: 8),
            _buildSideNavItem(
                Icons.settings_suggest_rounded, false, _navigateToSettings),
            const Spacer(),
            // Add button at bottom
            BreathingGlow(
              color: AppColors.primary,
              radius: 12,
              borderRadius: BorderRadius.circular(20),
              child: MagicPressWrapper(
                onTap: _navigateToProduction,
                pressScale: 0.92,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00FF88), Color(0xFF00D8FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(Icons.add_rounded,
                      color: Colors.black, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).moveX(begin: -40, end: 0);
  }

  Widget _buildSideNavItem(IconData icon, bool active, VoidCallback tap) {
    return MagicPressWrapper(
      onTap: tap,
      pressScale: 0.90,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: active
              ? AppColors.primary.withValues(alpha: 0.15)
              : Colors.transparent,
        ),
        child: Icon(
          icon,
          color: active ? AppColors.primary : Colors.white30,
          size: 22,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isSmall = Responsive.isSmallPhone(context);
    final scale = Responsive.fontScale(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome to the Studio",
                  style: Theme.of(context).textTheme.bodyMedium,
                ).animate().fadeIn(duration: 600.ms),
                Text(
                  "Visionary Artisan",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: isSmall ? 28 * scale : null,
                      ),
                  overflow: TextOverflow.ellipsis,
                ).animate().fadeIn(delay: 200.ms),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _buildCreditBadge(),
        ],
      ),
    );
  }

  Widget _buildCreditBadge() {
    return LaundryGlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      borderRadius: BorderRadius.circular(20),
      glowColor: AppColors.gold,
      child: ValueListenableBuilder<int>(
        valueListenable: tokenBalanceListenable,
        builder: (context, balance, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulsingDot(color: AppColors.gold, size: 7),
            const SizedBox(width: 8),
            Text(
              "$balance",
              style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              "CR",
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).scale(
        begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Hero banner — adaptive height via LayoutBuilder
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildHeroBanner(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final heroH = Responsive.heroHeight(context);
          final radius = constraints.maxWidth < 360 ? 28.0 : 40.0;

          return Container(
            height: heroH,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 60,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  InfinityComparisonSlider(
                    height: heroH,
                    beforeImage: Image.asset(
                      'assets/images/Laundry_Before.jpeg',
                      fit: BoxFit.cover,
                    ),
                    afterImage: Image.asset(
                      'assets/images/Laundry_After.jpeg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  // AI Studio badge
                  Positioned(
                    top: 20,
                    left: 20,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PulsingDot(
                                  color: AppColors.primary, size: 6),
                              const SizedBox(width: 6),
                              Text(
                                "AI STUDIO",
                                style: GoogleFonts.bricolageGrotesque(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Drag hint label
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Text(
                          "DRAG TO COMPARE",
                          style: GoogleFonts.dmSans(
                            color: Colors.white60,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: 500.ms).scale(
        begin: const Offset(0.96, 0.96),
        curve: Curves.easeOutCubic,
        duration: 700.ms);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Section header
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSectionHeader(
      BuildContext context, String title, String subtitle) {
    final hPad = Responsive.horizontalPadding(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.textMain,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Style carousel — adaptive card sizing via LayoutBuilder
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildStyleCarousel(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = Responsive.styleCardWidth(context);
        final carouselH = Responsive.styleCarouselHeight(context);
        final isTablet = constraints.maxWidth >= 600;

        return SizedBox(
          height: carouselH,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context) - 8,
            ),
            itemCount: mockLaundryStyles.length,
            itemBuilder: (context, index) {
              final style = mockLaundryStyles[index];
              return Container(
                width: cardW,
                margin: EdgeInsets.only(right: isTablet ? 24 : 16),
                child: SparkBurst(
                  sparkColor: AppColors.primary,
                  child: LaundryGlassContainer(
                    useOrganicShape: true,
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              ClipPath(
                                clipper: _ArchImageClipper(),
                                child: Image.asset(
                                  style.imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stack) => Container(
                                    color: AppColors.surface,
                                    child: const Center(
                                      child: Icon(Icons.local_laundry_service_rounded,
                                          color: Colors.white10, size: 40),
                                    ),
                                  ),
                                ),
                              ),
                              // Gradient scrim over image bottom
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        AppColors.surface
                                            .withValues(alpha: 0.9),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF00FF88),
                                        Color(0xFF00D8FF)
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_outward_rounded,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(isTablet ? 16 : 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                style.name,
                                style: GoogleFonts.bricolageGrotesque(
                                  color: AppColors.textMain,
                                  fontWeight: FontWeight.w800,
                                  fontSize: isTablet ? 15 : 13,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                style.description,
                                style: GoogleFonts.dmSans(
                                  color: AppColors.textSecondary,
                                  fontSize: isTablet ? 11 : 10,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: (700 + (index * 120)).ms).moveX(
                  begin: 40, end: 0, curve: Curves.easeOutCubic);
            },
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Secondary actions
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSecondaryActions(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isTablet = Responsive.isTabletOrLarger(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: isTablet
          ? Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    context,
                    "Trends",
                    "What's in season",
                    Icons.auto_graph_rounded,
                    const Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    context,
                    "Archive",
                    "Previous visions",
                    Icons.folder_copy_rounded,
                    const Color(0xFF8B5CF6),
                    onTap: _navigateToHistory,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                _buildActionButton(
                  context,
                  "Trends",
                  "What's in season",
                  Icons.auto_graph_rounded,
                  const Color(0xFF6366F1),
                ),
                const SizedBox(height: 12),
                _buildActionButton(
                  context,
                  "Archive",
                  "Previous visions",
                  Icons.folder_copy_rounded,
                  const Color(0xFF8B5CF6),
                  onTap: _navigateToHistory,
                ),
              ],
            ),
    ).animate().fadeIn(delay: 1000.ms).moveY(begin: 30, end: 0);
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    final isSmall = Responsive.isSmallPhone(context);

    return FloatingGlassCard(
      tint: color,
      borderRadius: 20,
      padding: EdgeInsets.all(isSmall ? 12 : 16),
      onTap: onTap ?? () {},
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmall ? 10 : 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: isSmall ? 20 : 22),
          ),
          SizedBox(width: isSmall ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.bricolageGrotesque(
                    color: AppColors.textMain,
                    fontSize: isSmall ? 14 : 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary,
                    fontSize: isSmall ? 11 : 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 20),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Arch image clipper — gives style cards their distinctive laundry arch shape
// ─────────────────────────────────────────────────────────────────────────────

class _ArchImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final archY = size.height * 0.55;
    final path = Path();
    path.moveTo(0, archY);
    path.cubicTo(
      0, archY * 0.30,
      cx * 0.40, 0,
      cx, 0,
    );
    path.cubicTo(
      cx + cx * 0.60, 0,
      size.width, archY * 0.30,
      size.width, archY,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}
