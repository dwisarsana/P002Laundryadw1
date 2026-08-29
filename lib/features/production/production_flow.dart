import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:laundry_ai/core/constants/app_colors.dart';
import 'package:laundry_ai/core/storage/storage_service.dart';
import 'package:laundry_ai/features/result/result_screen.dart';
import 'package:laundry_ai/mock/mock_laundry_styles.dart';
import 'package:laundry_ai/mock/mock_decor_types.dart';
import 'package:laundry_ai/src/constant.dart';
import 'package:laundry_ai/widgets/atmospheric_background.dart';

// Import Stages
import 'widgets/stage1_import.dart';
import 'widgets/stage2_structure.dart';
import 'widgets/stage3_customization.dart';
import 'widgets/stage4_transformation.dart';
import 'package:laundry_ai/core/storage/file_persistence_service.dart';

class ProductionFlow extends StatefulWidget {
  const ProductionFlow({super.key});

  @override
  State<ProductionFlow> createState() => _ProductionFlowState();
}

class _ProductionFlowState extends State<ProductionFlow> with TickerProviderStateMixin {
  int _currentStage = 0;

  // Selection State
  LaundryStyle? _selectedStyle;
  String _generatedPrompt = '';
  File? _originalImage;

  void _nextStage() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentStage++;
    });
  }

  void _prevStage() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_currentStage > 0) _currentStage--;
    });
  }

  final List<_StageInfo> _stages = [
    const _StageInfo(Icons.camera_alt_rounded, "Import"),
    const _StageInfo(Icons.architecture_rounded, "Style"),
    const _StageInfo(Icons.tune_rounded, "Studio"),
    const _StageInfo(Icons.auto_awesome_rounded, "Synthesize"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          
          // Cosmic Particles for "Cool" factor
          ...List.generate(30, (i) => Positioned(
            left: (i * 137 % 400).toDouble(),
            top: (i * 243 % 800).toDouble(),
            child: Container(
              width: 3, height: 3,
              decoration: BoxDecoration(
                color: AppColors.crystalAquaBlue.withValues(alpha: 0.6), 
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.crystalAquaBlue, blurRadius: 6)]
              ),
            ).animate(onPlay: (c) => c.repeat())
             .moveY(begin: 100, end: -300, duration: (4 + i).seconds)
             .fadeOut(duration: (4 + i).seconds),
          )),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                _buildVisionaryHUD(context),
                const SizedBox(height: 16),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 900),
                    switchInCurve: Curves.easeOutExpo,
                    switchOutCurve: Curves.easeInExpo,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: <Widget>[
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (child, animation) {
                      final isIncoming = child.key == ValueKey(_currentStage);
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: isIncoming ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.8, end: 1.0).animate(animation),
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: _buildStageContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisionaryHUD(BuildContext context) {
    if (_currentStage == 3) return const SizedBox.shrink(); // Hide HUD during generation

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
             BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 30,
            )
          ]
        ),
        child: Row(
          children: [
            // Back/Close Action
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                if (_currentStage > 0) _prevStage();
                else Navigator.pop(context);
              },
              child: Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                   color: Colors.white.withValues(alpha: 0.05),
                   shape: BoxShape.circle,
                ),
                child: Icon(_currentStage == 0 ? Icons.close_rounded : Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
            
            // Dynamic Progress Nodes
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                   // Track Line
                   Positioned(
                     left: 10, right: 10,
                     child: Container(height: 2, color: Colors.white.withValues(alpha: 0.05)),
                   ),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                     children: List.generate(3, (index) {
                       final isActive = index <= _currentStage;
                       final isCurrent = index == _currentStage;
                       return Container(
                         width: isCurrent ? 32 : 12,
                         height: 12,
                         decoration: BoxDecoration(
                           color: isActive ? AppColors.primary : Colors.white.withValues(alpha: 0.2),
                           borderRadius: BorderRadius.circular(6),
                           boxShadow: isActive ? [BoxShadow(color: AppColors.primary, blurRadius: 12)] : [],
                         ),
                       ).animate(target: isCurrent ? 1 : 0).scaleX(begin: 1.0, end: 1.5);
                     }),
                   ),
                ],
              ),
            ),

            // Stage Title
            SizedBox(
              width: 100,
              child: Center(
                child: Text(
                  _stages[_currentStage].label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Bricolage Grotesque',
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ).animate(key: ValueKey(_currentStage)).fadeIn().slideX(),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(begin: -1, end: 0, curve: Curves.easeOutBack, duration: 800.ms);
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.grey[900]?.withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text("Production Studio", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 32),
            ...List.generate(4, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  Icon(_stages[i].icon, color: AppColors.crystalAquaBlue, size: 24),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_stages[i].label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(_getHelpText(i), style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  String _getHelpText(int index) {
    switch (index) {
      case 0: return "Import a clean photo of your space.";
      case 1: return "Select a base aesthetic conceptual style.";
      case 2: return "Fine-tune and customize each detail.";
      case 3: return "AI synthesizes your unique masterpiece.";
      default: return "";
    }
  }

  Widget _buildStageContent() {
    switch (_currentStage) {
      case 0:
        return Stage1Import(
          key: const ValueKey(0),
          onNext: _nextStage,
          onImagePicked: (file) async {
            final persistedFile = await FilePersistenceService().persistImage(file);
            setState(() => _originalImage = persistedFile);
          },
        );
      case 1:
        return Stage2Structure(
          key: const ValueKey(1),
          onSelect: (style) {
            setState(() => _selectedStyle = style);
            StorageService().setString(StorageService.keySelectedLaundryStyle, style.id);
            _nextStage();
          },
        );
      case 2:
        return Stage3Customization(
          key: const ValueKey(2),
          waterTypes: mockDecorTypes,
          selectedStyle: _selectedStyle,
          originalImage: _originalImage,
          onGenerate: (decor, tile, lighting, light, prompt) async {
            final allowed = await PremiumGate.checkGate(context);
            if (!allowed) return;

            setState(() => _generatedPrompt = prompt);
            StorageService().setString(StorageService.keySelectedDecorType, decor.id);
            StorageService().setString(StorageService.keySelectedFlooringMaterial, tile);
            StorageService().setString(StorageService.keyLightingMode, lighting);
            StorageService().setDouble(StorageService.keyNaturalLight, light);
            _nextStage();
          },
        );
      case 3:
        if (_originalImage == null) {
          // Safety fallback: if image is missing, go back to import
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() => _currentStage = 0);
          });
          return Container();
        }
        return Stage4Transformation(
          key: const ValueKey(3),
          originalImage: _originalImage!,
          prompt: _generatedPrompt,
          onComplete: (resultUrl) {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, _, __) => ResultScreen(
                  originalImage: _originalImage,
                  resultUrl: resultUrl ?? '',
                  prompt: _generatedPrompt,
                ),
                transitionsBuilder: (context, animation, _, child) => FadeTransition(opacity: animation, child: child),
                transitionDuration: const Duration(milliseconds: 1000),
              ),
            );
          },
        );
      default: return Container();
    }
  }
}

class _StageInfo {
  final IconData icon;
  final String label;
  const _StageInfo(this.icon, this.label);
}
