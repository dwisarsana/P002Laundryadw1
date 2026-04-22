import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';

import 'package:garden_ai/core/constants/app_colors.dart';
import 'package:garden_ai/widgets/bloom_animated_button.dart';
import 'package:garden_ai/widgets/nature_glass_container.dart';

class Stage1Import extends StatefulWidget {
  final VoidCallback onNext;
  final Function(File) onImagePicked;

  const Stage1Import({
    super.key,
    required this.onNext,
    required this.onImagePicked,
  });

  @override
  State<Stage1Import> createState() => _Stage1ImportState();
}

class _Stage1ImportState extends State<Stage1Import>
    with TickerProviderStateMixin {
  late AnimationController _scanController;

  bool _isAnalyzing = false;
  bool _imageSelected = false;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(vsync: this, duration: 3.seconds);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _onImageSourceSelected(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source);

    if (image == null) return;

    HapticFeedback.mediumImpact();

    setState(() {
      _pickedImage = File(image.path);
      _isAnalyzing = true;
      _imageSelected = false;
    });

    _scanController.repeat();

    await Future.delayed(2.seconds);

    if (!mounted) return;

    setState(() {
      _isAnalyzing = false;
      _imageSelected = true;
    });

    _scanController.stop();
    HapticFeedback.heavyImpact();

    widget.onImagePicked(_pickedImage!);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),

          /// TITLE
          Text(
            "CAPTURE SPACE",
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 600.ms).moveY(begin: 20, end: 0),

          const SizedBox(height: 12),

          /// SUBTITLE
          Text(
            "Initialize your architectural vision",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white60,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 40),

          /// 🔥 PREMIUM UPLOAD BOX
          _buildUploadContainer(),

          const SizedBox(height: 32),

          AnimatedSwitcher(
            duration: 400.ms,
            child: _imageSelected
                ? _buildCompletionState()
                : _isAnalyzing
                    ? const SizedBox.shrink()
                    : _buildSourceOptions(),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// ===============================
  /// 🚀 PREMIUM UPLOAD CONTAINER
  /// ===============================
  Widget _buildUploadContainer() {
    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTap: !_isAnalyzing
            ? () => _onImageSourceSelected(ImageSource.gallery)
            : null,
        child: Stack(
          children: [
            /// GLOW BACKGROUND
            AnimatedContainer(
                  duration: 2.seconds,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      radius: _isAnalyzing ? 1.2 : 0.8,
                    ),
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  duration: 3.seconds,
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1.05, 1.05),
                ),

            /// GLASS BASE
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                color: Colors.white.withValues(alpha: 0.03),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),

            /// GRID
            if (!_imageSelected && !_isAnalyzing)
              CustomPaint(painter: _GridPainter()),

            /// CONTENT
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: _isAnalyzing
                  ? _buildAnalyzingState()
                  : _imageSelected
                  ? _buildSuccessState()
                  : _buildIdleState(),
            ),

            /// BORDER GLOW
            Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      width: 1.5,
                      color: _isAnalyzing
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fade(begin: 0.3, end: 0.8, duration: 2.seconds),
          ],
        ),
      ),
    );
  }

  /// ===============================
  /// IDLE
  /// ===============================
  Widget _buildIdleState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.document_scanner_outlined, size: 52, color: Colors.white30)
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(duration: 1.2.seconds),

        const SizedBox(height: 16),

        Text("Scan or Upload", style: Theme.of(context).textTheme.titleMedium),

        const SizedBox(height: 6),

        Text(
          "AI will analyze your space",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.white54),
        ),
      ],
    );
  }

  /// ===============================
  /// ANALYZING
  /// ===============================
  Widget _buildAnalyzingState() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_pickedImage != null) Image.file(_pickedImage!, fit: BoxFit.cover),

        Container(color: Colors.black.withValues(alpha: 0.6)),

        AnimatedBuilder(
          animation: _scanController,
          builder: (_, __) {
            return Positioned(
              top: _scanController.value * 500 - 80,
              left: 0,
              right: 0,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        const Center(child: CupertinoActivityIndicator(radius: 14)),
      ],
    );
  }

  /// ===============================
  /// SUCCESS
  /// ===============================
  Widget _buildSuccessState() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_pickedImage != null) Image.file(_pickedImage!, fit: BoxFit.cover),

        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.85),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        const Positioned(
          top: 16,
          right: 16,
          child: Icon(Icons.verified, color: AppColors.primary, size: 30),
        ),

        Positioned(
          bottom: 20,
          left: 20,
          child: Text(
            "AI READY",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ],
    );
  }

  /// ===============================
  /// OPTIONS
  /// ===============================
  Widget _buildSourceOptions() {
    return Column(
      children: [
        _SourceCard(
          icon: Icons.camera_alt,
          title: "Scan Room",
          subtitle: "Use camera",
          onTap: () => _onImageSourceSelected(ImageSource.camera),
        ),
        const SizedBox(height: 16),
        _SourceCard(
          icon: Icons.photo_library,
          title: "From Gallery",
          subtitle: "Pick image",
          onTap: () => _onImageSourceSelected(ImageSource.gallery),
        ),
      ],
    );
  }

  /// ===============================
  /// COMPLETE
  /// ===============================
  Widget _buildCompletionState() {
    return Column(
      children: [
        BotanicalGlassContainer(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.primary),
              const SizedBox(width: 12),
              const Expanded(child: Text("Space ready")),
            ],
          ),
        ),
        const SizedBox(height: 24),
        BloomAnimatedButton(
          text: "Continue",
          icon: Icons.arrow_forward,
          onTap: widget.onNext,
        ),
      ],
    );
  }
}

/// ===============================
/// GRID PAINTER
/// ===============================
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    const spacing = 30.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => true;
}

/// ===============================
/// SOURCE CARD
/// ===============================
class _SourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: BotanicalGlassContainer(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                Text(subtitle, style: const TextStyle(color: Colors.white60)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
