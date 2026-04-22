import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:garden_ai/core/constants/app_colors.dart';
import 'package:garden_ai/mock/mock_garden_styles.dart';
import 'package:garden_ai/mock/mock_decor_types.dart';
import 'package:garden_ai/widgets/bloom_animated_button.dart';
import 'package:garden_ai/widgets/nature_glass_container.dart';

class Stage3Customization extends StatefulWidget {
  final List<DecorType> waterTypes;
  final GardenStyle? selectedStyle;
  final File? originalImage;
  final Function(DecorType, String, String, double, String) onGenerate;

  const Stage3Customization({
    super.key,
    required this.waterTypes,
    this.selectedStyle,
    this.originalImage,
    required this.onGenerate,
  });

  @override
  State<Stage3Customization> createState() => _Stage3CustomizationState();
}

class _Stage3CustomizationState extends State<Stage3Customization>
    with TickerProviderStateMixin {
  String _selectedHardscape = 'Gravel Path';
  String _selectedWaterFeature = 'Classic Fountain';
  String _selectedPlanting = 'Tropical Palms';
  String _selectedFurniture = 'Modern Lounge';
  String _selectedLighting = 'Golden Hour';
  double _naturalLight = 0.85;
  final Set<String> _selectedDetails = {'Garden Lighting'};
  bool _showSummary = false;
  late DecorType _selectedWater;
  bool _userEditedPrompt = false;

  late AnimationController _previewPulse;
  late AnimationController _waterWaveController;
  late TextEditingController _promptController;

  final List<TileOption> _hardscapes = [
    const TileOption('Gravel Path', Color(0xFFD1D5DB), Icons.scatter_plot),
    const TileOption('Natural Stone', Color(0xFF94A3B8), Icons.grid_on),
    const TileOption('Wooden Deck', Color(0xFF8B5A2B), Icons.view_day),
    const TileOption(
      'Slate Tiles',
      Color(0xFF475569),
      Icons.calendar_view_month,
    ),
    const TileOption('Artificial Turf', Color(0xFF22C55E), Icons.grass),
  ];

  final List<TileOption> _waterFeatures = [
    const TileOption('Classic Fountain', Color(0xFF64748B), Icons.water_drop),
    const TileOption('Koi Pond', Color(0xFF0F172A), Icons.waves),
    const TileOption('Modern Waterfall', Color(0xFFD4E8F0), Icons.water),
    const TileOption('Bird Bath', Color(0xFFCBD5E1), Icons.flutter_dash),
    const TileOption('None', Color(0xFFF1F5F9), Icons.close_rounded),
  ];

  final List<TileOption> _plantings = [
    const TileOption('Tropical Palms', Color(0xFF15803D), Icons.eco),
    const TileOption('English Roses', Color(0xFFBE123C), Icons.filter_vintage),
    const TileOption('Desert Cacti', Color(0xFFB45309), Icons.wb_sunny),
    const TileOption('Bamboo Grove', Color(0xFF4D7C0F), Icons.park),
    const TileOption(
      'Wildflower Meadow',
      Color(0xFF7E22CE),
      Icons.local_florist,
    ),
  ];

  final List<_ShapeOption> _furnitures = [
    const _ShapeOption('Modern Lounge', Icons.deck, 'Sleek outdoor seating'),
    const _ShapeOption('Rustic Bench', Icons.chair, 'Classic wooden feel'),
    const _ShapeOption('Dining Set', Icons.table_restaurant, 'Outdoor meals'),
    const _ShapeOption('Hammock', Icons.bed, 'Lazy relaxation'),
  ];

  final List<LightingOption> _lighting = [
    const LightingOption('Morning Sun', Color(0xFFFEF3C7), Icons.wb_sunny),
    const LightingOption('Golden Hour', Color(0xFFFDE68A), Icons.wb_twilight),
    const LightingOption('Twilight', Color(0xFFE0E7FF), Icons.nights_stay),
    const LightingOption('Overcast', Color(0xFFF3F4F6), Icons.cloud),
  ];

  final List<_AccessoryOption> _details = [
    const _AccessoryOption(
      'Garden Lighting',
      Icons.lightbulb,
      Color(0xFFFBBF24),
    ),
    const _AccessoryOption('Fire Pit', Icons.fireplace, Color(0xFFEF4444)),
    const _AccessoryOption('Statue', Icons.person, Color(0xFF94A3B8)),
    const _AccessoryOption('Pergola', Icons.roofing, Color(0xFF8B5CF6)),
    const _AccessoryOption('Bird House', Icons.home, Color(0xFFF59E0B)),
  ];

  @override
  void initState() {
    super.initState();
    _selectedWater = widget.waterTypes.first;

    _previewPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _waterWaveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _promptController = TextEditingController(text: _generatePromptText());
  }

  String _generatePromptText() {
    final styleStr = widget.selectedStyle?.name ?? "Modern";
    final detailsStr = _selectedDetails.isEmpty
        ? "high-end garden elements"
        : _selectedDetails.join(", ");

    return "A premium $styleStr landscape design. "
        "Hardscape: $_selectedHardscape. "
        "Water Feature: $_selectedWaterFeature. "
        "Planting: $_selectedPlanting. "
        "Outdoor Furniture: $_selectedFurniture. "
        "The palette is inspired by ${_selectedWater.name} with ${(_naturalLight * 100).toInt()}% natural sunlight. "
        "Featuring $detailsStr. Ultra-realistic, 8k resolution, cinematic landscape photography.";
  }

  void _updatePrompt() {
    if (!_userEditedPrompt) {
      _promptController.text = _generatePromptText();
    }
  }

  @override
  void dispose() {
    _previewPulse.dispose();
    _waterWaveController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Widget _buildPromptInput() {
    return BotanicalGlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "STUDIO PROMPT",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Bricolage Grotesque',
                  letterSpacing: 2,
                  color: AppColors.textMain,
                ),
              ),
              const Spacer(),
              _buildRefineTag(),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _promptController,
            maxLines: 4,
            onChanged: (v) => _userEditedPrompt = true,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: "Describe your dream garden...",
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey.withValues(alpha: 0.1)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: Colors.grey[400],
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  "Prompt updates automatically as you change options",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildRefineTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _userEditedPrompt
              ? [const Color(0xFFF59E0B), const Color(0xFFD97706)]
              : [AppColors.crystalAquaBlue, const Color(0xFF0EA5E9)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                (_userEditedPrompt ? Colors.orange : AppColors.crystalAquaBlue)
                    .withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _userEditedPrompt ? Icons.edit_note_rounded : Icons.brush_rounded,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            _userEditedPrompt ? "User Modified" : "Auto-Refined",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Header with Live Preview
            _buildHeader(),

            const SizedBox(height: 8),

            // Scrollable Content
            Expanded(
              child: AnimatedSwitcher(
                duration: 400.ms,
                child: _showSummary
                    ? _buildSummaryView()
                    : _buildCustomizationView(),
              ),
            ),
          ],
        ),

        // Floating Original Image Preview
        if (widget.originalImage != null)
          Positioned(
            right: 24,
            top: 200, // Positioned below the main preview header
            child:
                GestureDetector(
                      onTap: () => _showOriginalImageFullscreen(),
                      child: Hero(
                        tag: 'original_image_preview',
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Image.file(
                              widget.originalImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.broken_image_rounded,
                                      color: Colors.grey,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .scale(delay: 800.ms, curve: Curves.easeOutBack),
          ),
      ],
    );
  }

  void _showOriginalImageFullscreen() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: InteractiveViewer(
                child: Image.file(
                  widget.originalImage!,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: Colors.white,
                      size: 100,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Positioned(
              bottom: 40,
              child: Text(
                "Your Original Garden",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                      "ARTISAN\nCOMMAND",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Bricolage Grotesque',
                        height: 1.0,
                        letterSpacing: -1,
                        color: AppColors.textMain,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 800.ms)
                    .moveX(begin: -20, end: 0, curve: Curves.easeOutBack),
                const SizedBox(height: 12),
                // Selection counter
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    "CONSTRUCTING: ${_selectedDetails.length} MODULES",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.2, end: 0),
              ],
            ),
          ),

          // Live Preview Card - Larger & Interactive
          GestureDetector(
            onTap: () => _showPreviewFullscreen(),
            child: AnimatedBuilder(
              animation: _previewPulse,
              builder: (context, child) {
                return Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: _selectedWater.baseColor.withValues(
                          alpha: 0.2 + _previewPulse.value * 0.15,
                        ),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Base water color
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _selectedWater.baseColor.withValues(alpha: 0.3),
                            _selectedWater.baseColor.withValues(
                              alpha: _naturalLight,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Tile pattern overlay
                    Container(color: _getTileColor().withValues(alpha: 0.1)),

                    // Water wave animation
                    AnimatedBuilder(
                      animation: _waterWaveController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _MiniWavePainter(
                            progress: _waterWaveController.value,
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        );
                      },
                    ),

                    // Room layout outline
                    Center(
                      child: Icon(
                        _getShapeIcon(),
                        color: Colors.white.withValues(alpha: 0.4),
                        size: 32,
                      ),
                    ),

                    // Lighting overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.3, -0.3),
                          radius: 1.2,
                          colors: [
                            _getLightingColor().withValues(alpha: 0.25),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    // Expand indicator
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.fullscreen_rounded,
                          size: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ),

                    // Border
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: -10, end: 0);
  }

  Widget _buildCustomizationView() {
    return ListView(
      key: const ValueKey('customize'),
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      children: [
        // ============ CORE PROMPT ============
        _buildPromptInput(),

        const SizedBox(height: 32),

        // ============ LANDSCAPE CORE MODULES ============
        _buildModuleHeader("Landscape Core", "Foundation elements"),
        _buildSection(
          icon: Icons.layers_rounded,
          title: "Hardscape",
          subtitle: _selectedHardscape,
          child: SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _hardscapes.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _hardscapes[index];
                final isSelected = _selectedHardscape == item.name;
                return _buildGenericCard(item, isSelected, (name) {
                  setState(() {
                    _selectedHardscape = name;
                    _updatePrompt();
                  });
                });
              },
            ),
          ),
        ),

        _buildSection(
          icon: Icons.water_drop_rounded,
          title: "Water System",
          subtitle: _selectedWaterFeature,
          child: SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _waterFeatures.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _waterFeatures[index];
                final isSelected = _selectedWaterFeature == item.name;
                return _buildGenericCard(item, isSelected, (name) {
                  setState(() {
                    _selectedWaterFeature = name;
                    _updatePrompt();
                  });
                });
              },
            ),
          ),
        ),

        const SizedBox(height: 32),

        // ============ ATMOSPHERIC MODULES ============
        _buildModuleHeader("Atmospheric Layers", "Aesthetic finishing"),

        _buildSection(
          icon: Icons.eco_rounded,
          title: "Planting Scheme",
          subtitle: _selectedPlanting,
          child: SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _plantings.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _plantings[index];
                final isSelected = _selectedPlanting == item.name;
                return _buildGenericCard(item, isSelected, (name) {
                  setState(() {
                    _selectedPlanting = name;
                    _updatePrompt();
                  });
                });
              },
            ),
          ),
        ),

        _buildSection(
          icon: Icons.deck_rounded,
          title: "Furniture",
          subtitle: _selectedFurniture,
          child: SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _furnitures.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = _furnitures[index];
                final isSelected = _selectedFurniture == item.name;
                return _buildShapeCard(item, isSelected);
              },
            ),
          ),
        ),

        _buildSection(
          icon: Icons.palette_rounded,
          title: "Color Palette",
          subtitle: _selectedWater.name,
          child: SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: widget.waterTypes.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final type = widget.waterTypes[index];
                final isSelected = _selectedWater.id == type.id;
                return _buildDecorTypeCard(type, isSelected);
              },
            ),
          ),
        ),

        const SizedBox(height: 24),

        _buildSection(
          icon: Icons.lightbulb_outline_rounded,
          title: "Lighting",
          subtitle: _selectedLighting,
          child: SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _lighting.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final light = _lighting[index];
                final isSelected = _selectedLighting == light.name;
                return _buildLightingCard(light, isSelected);
              },
            ),
          ),
        ),

        const SizedBox(height: 24),

        _buildSection(
          icon: Icons.wb_sunny_rounded,
          title: "Sunlight",
          subtitle: "${(_naturalLight * 100).toInt()}% Intensity",
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _buildClaritySlider(),
          ),
        ),

        const SizedBox(height: 24),

        _buildSection(
          icon: Icons.extension_rounded,
          title: "Final Details",
          subtitle: "${_selectedDetails.length} selected",
          child: _buildAccessoriesGrid(),
        ),

        const SizedBox(height: 36),

        // Review & Generate Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BloomAnimatedButton(
            text: "Review & Generate",
            icon: Icons.preview_rounded,
            onTap: () {
              HapticFeedback.mediumImpact();
              setState(() => _showSummary = true);
            },
          ),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  // ============================================================
  // SUMMARY VIEW
  // ============================================================
  Widget _buildSummaryView() {
    return ListView(
      key: const ValueKey('summary'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 8),

        // Back to edit
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() => _showSummary = false);
          },
          child: Row(
            children: [
              Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: AppColors.crystalAquaBlue,
              ),
              const SizedBox(width: 6),
              Text(
                "Back to editing",
                style: TextStyle(
                  color: AppColors.crystalAquaBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Preview Card - Large
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _selectedWater.baseColor.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _selectedWater.baseColor.withValues(alpha: 0.4),
                        _selectedWater.baseColor.withValues(
                          alpha: _naturalLight,
                        ),
                        _selectedWater.baseColor.withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),
                Container(color: _getTileColor().withValues(alpha: 0.08)),
                AnimatedBuilder(
                  animation: _waterWaveController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _MiniWavePainter(
                        progress: _waterWaveController.value,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    );
                  },
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.4, -0.4),
                      radius: 1.5,
                      colors: [
                        _getLightingColor().withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getShapeIcon(),
                        size: 48,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "$_selectedWaterFeature • $_selectedHardscape",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn().scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          curve: Curves.easeOutCubic,
        ),

        const SizedBox(height: 24),
        _buildPromptInput(),
        const SizedBox(height: 32),

        // Summary Title
        const Text(
          "Design Details",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Review your selections before generating",
          style: TextStyle(fontSize: 13, color: Colors.grey[500]),
        ),

        const SizedBox(height: 20),

        // Summary Items
        _SummaryItem(
          icon: Icons.layers_rounded,
          label: "Hardscape material",
          value: _selectedHardscape,
          color: const Color(0xFF6366F1),
        ),
        _SummaryItem(
          icon: Icons.water_drop_rounded,
          label: "Water feature",
          value: _selectedWaterFeature,
          color: const Color(0xFF8B5CF6),
        ),
        _SummaryItem(
          icon: Icons.eco_rounded,
          label: "Planting scheme",
          value: _selectedPlanting,
          color: const Color(0xFFD946EF),
        ),
        _SummaryItem(
          icon: Icons.deck_rounded,
          label: "Garden furniture",
          value: _selectedFurniture,
          color: const Color(0xFFEC4899),
        ),
        _SummaryItem(
          icon: Icons.palette_rounded,
          label: "Color palette",
          value: _selectedWater.name,
          color: _selectedWater.baseColor,
        ),
        _SummaryItem(
          icon: Icons.lightbulb_outline_rounded,
          label: "Atmosphere",
          value: _selectedLighting,
          color: const Color(0xFFF59E0B),
        ),
        _SummaryItem(
          icon: Icons.opacity_rounded,
          label: "Sunlight intensity",
          value: "${(_naturalLight * 100).toInt()}%",
          color: const Color(0xFF10B981),
        ),

        // Details
        if (_selectedDetails.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_mosaic_rounded,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Garden Upgrades",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedDetails.map((det) {
                    final option = _details.firstWhere(
                      (d) => d.name == det,
                      orElse: () => _details.first,
                    );
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: option.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: option.color.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(option.icon, size: 14, color: option.color),
                          const SizedBox(width: 6),
                          Text(
                            det,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: option.color,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),

        // Render Time Estimate
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.crystalAquaBlue.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.crystalAquaBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: AppColors.crystalAquaBlue,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Estimated Design Time",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    "${10 + _selectedDetails.length * 2} - ${15 + _selectedDetails.length * 2} seconds",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.crystalAquaBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // Generate Button
        BloomAnimatedButton(
          text: "Generate Garden AI",
          icon: Icons.auto_awesome_rounded,
          onTap: () {
            HapticFeedback.heavyImpact();
            widget.onGenerate(
              _selectedWater,
              _selectedHardscape,
              _selectedLighting,
              _naturalLight,
              _promptController.text,
            );
          },
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  // ============================================================
  // SECTION BUILDER
  // ============================================================
  Widget _buildModuleHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Syne',
                  letterSpacing: 3,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.3),
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Syne',
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 600.ms).slideX(begin: 0.1, end: 0),
        const SizedBox(height: 14),
        SizedBox(
          child: child
              .animate()
              .fadeIn(delay: 200.ms)
              .scale(begin: const Offset(0.98, 0.98)),
        ),
      ],
    );
  }

  // ============================================================
  // HELPER CARD WIDGETS
  // ============================================================
  Widget _buildShapeCard(_ShapeOption mirror, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _selectedFurniture = mirror.name;
          _updatePrompt();
        });
      },
      child: BotanicalGlassContainer(
        width: 150,
        isSelected: isSelected,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(
              mirror.icon,
              color: isSelected ? Colors.white : Colors.white24,
              size: 28,
            ),
            const Spacer(),
            Text(
              mirror.name.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              mirror.description,
              style: TextStyle(color: Colors.white38, fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericCard(
    TileOption item,
    bool isSelected,
    Function(String) onSelect,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onSelect(item.name);
      },
      child: BotanicalGlassContainer(
        width: 110,
        isSelected: isSelected,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: item.color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              item.name.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: isSelected ? Colors.white : Colors.white24,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CLARITY SLIDER
  // ============================================================
  Widget _buildClaritySlider() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceGlass),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Visual clarity preview
          SizedBox(
            height: 48,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: List.generate(20, (i) {
                  final t = i / 19.0;
                  return Expanded(
                    child: Container(
                      color: _selectedWater.baseColor.withValues(
                        alpha: 0.1 + t * 0.7,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.blur_on_rounded,
                    size: 16,
                    color: AppColors.textDark.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Cloudy",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textDark.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "Crystal",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textDark.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.blur_off_rounded,
                    size: 16,
                    color: AppColors.textDark.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 8),

          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.1),
              thumbColor: AppColors.textMain,
              thumbShape: const CustomThumbShape(),
              trackHeight: 6,
              overlayColor: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: _naturalLight,
              onChanged: (val) => setState(() {
                _naturalLight = val;
                _updatePrompt();
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACCESSORIES GRID
  // ============================================================
  Widget _buildAccessoriesGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _details.map((acc) {
          final isSelected = _selectedDetails.contains(acc.name);
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                if (isSelected) {
                  _selectedDetails.remove(acc.name);
                } else {
                  _selectedDetails.add(acc.name);
                }
                _updatePrompt();
              });
            },
            child: AnimatedContainer(
              duration: 250.ms,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? acc.color.withValues(alpha: 0.1)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? acc.color : AppColors.surfaceGlass,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: acc.color.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    acc.icon,
                    size: 18,
                    color: isSelected ? acc.color : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    acc.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? acc.color : AppColors.textSecondary,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: acc.color,
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ============================================================
  // EXISTING CARDS (Water, Tile, Lighting)
  // ============================================================
  Widget _buildDecorTypeCard(DecorType type, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedWater = type;
          _updatePrompt();
        });
      },
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeOutCubic,
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceGlass,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: type.baseColor.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 17.5 : 19),
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        type.baseColor.withValues(alpha: 0.4),
                        type.baseColor.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      if (isSelected)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.2),
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: 0.1),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Center(
                        child: Icon(
                          Icons.water_drop_rounded,
                          size: 32,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textMain,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : AppColors.surface,
                  child: Center(
                    child: Text(
                      type.name.split(' ').first,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLightingCard(LightingOption light, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedLighting = light.name;
          _updatePrompt();
        });
      },
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeOutCubic,
        width: 90,
        decoration: BoxDecoration(
          color: isSelected
              ? light.color.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? light.color
                : Colors.grey.withValues(alpha: 0.12),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: light.color.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              light.icon,
              size: 28,
              color: isSelected
                  ? light.color
                  : Colors.grey.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 6),
            Text(
              light.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? light.color
                    : AppColors.textDark.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================
  Color _getLightingColor() {
    return _lighting
        .firstWhere(
          (l) => l.name == _selectedLighting,
          orElse: () => _lighting.first,
        )
        .color;
  }

  Color _getTileColor() {
    return _hardscapes
        .firstWhere(
          (h) => h.name == _selectedHardscape,
          orElse: () => _hardscapes.first,
        )
        .color;
  }

  IconData _getShapeIcon() {
    return _furnitures
        .firstWhere(
          (f) => f.name == _selectedFurniture,
          orElse: () => _furnitures.first,
        )
        .icon;
  }

  void _showPreviewFullscreen() {
    showDialog(
      context: context,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Scaffold(
          backgroundColor: Colors.black87,
          body: Center(
            child: Hero(
              tag: 'room-preview',
              child: Container(
                margin: const EdgeInsets.all(24),
                height: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: _selectedWater.baseColor.withValues(alpha: 0.4),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _selectedWater.baseColor.withValues(alpha: 0.3),
                              _selectedWater.baseColor.withValues(
                                alpha: _naturalLight,
                              ),
                              _selectedWater.baseColor.withValues(alpha: 0.6),
                            ],
                          ),
                        ),
                      ),
                      Container(color: _getTileColor().withValues(alpha: 0.08)),
                      Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.3, -0.3),
                            radius: 1.5,
                            colors: [
                              _getLightingColor().withValues(alpha: 0.25),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getShapeIcon(),
                              size: 64,
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "$_selectedWaterFeature Garden",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "$_selectedHardscape • $_selectedLighting",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.4),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DATA CLASSES
// ============================================================
class TileOption {
  final String name;
  final Color color;
  final IconData icon;
  const TileOption(this.name, this.color, this.icon);
}

class LightingOption {
  final String name;
  final Color color;
  final IconData icon;
  const LightingOption(this.name, this.color, this.icon);
}

class _ShapeOption {
  final String name;
  final IconData icon;
  final String description;
  const _ShapeOption(this.name, this.icon, this.description);
}

class _AccessoryOption {
  final String name;
  final IconData icon;
  final Color color;
  const _AccessoryOption(this.name, this.icon, this.color);
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomThumbShape extends RoundSliderThumbShape {
  const CustomThumbShape() : super(enabledThumbRadius: 14);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;
    canvas.drawCircle(center, 14, Paint()..color = Colors.white);
    canvas.drawCircle(center, 8, Paint()..color = AppColors.crystalAquaBlue);
  }
}

class _MiniWavePainter extends CustomPainter {
  final double progress;
  final Color color;
  _MiniWavePainter({required this.progress, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path();
    path.moveTo(0, size.height * 0.5);
    for (double x = 0; x <= size.width; x += 1) {
      path.lineTo(
        x,
        size.height * 0.5 +
            sin((x / size.width * 2 * pi) + progress * 2 * pi) * 3,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
