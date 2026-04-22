import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:garden_ai/core/constants/app_colors.dart';
import 'package:garden_ai/core/utils/responsive.dart';
import 'package:garden_ai/widgets/nature_glass_container.dart';
import 'package:garden_ai/widgets/atmospheric_background.dart';
import 'package:garden_ai/src/constant.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _devMode = false;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final dev = await isDeveloperModeEnabled();
    if (mounted) setState(() => _devMode = dev);
  }

  @override
  Widget build(BuildContext context) {
    return Responsive(
      mobile: _buildLayout(context, isCompact: true),
      tablet: _buildLayout(context, isCompact: false),
      desktop: _buildLayout(context, isCompact: false),
    );
  }

  Widget _buildLayout(BuildContext context, {required bool isCompact}) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: isCompact ? 24 : 60, vertical: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    isCompact ? _buildUserInfoCard() : _buildUserInfoCardWide(),
                    const SizedBox(height: 40),
                    _buildSectionTitle("OPERATIONS"),
                    const SizedBox(height: 12),
                    _buildSettingsItem(icon: Icons.restore_rounded, title: "Restore Entitlements", sub: "Sync with App Store", col: Colors.indigoAccent, tap: () async {
                      final ok = await restorePurchases();
                      if (mounted) _showFeedback(ok ? "Sync complete!" : "No active session found.");
                    }),
                    const SizedBox(height: 16),
                    _buildSettingsItem(icon: Icons.delete_sweep_rounded, title: "Purge Local Storage", sub: "Reset studio defaults", col: Colors.redAccent, tap: _confirmClearData),
                    const SizedBox(height: 40),
                    _buildSectionTitle("SYSTEM LAB"),
                    const SizedBox(height: 12),
                    _buildSettingsItem(icon: Icons.privacy_tip_outlined, title: "Privacy Protocol", sub: "Data encryption terms", col: Colors.tealAccent, tap: () => launchUrl(Uri.parse(kPrivacyPolicyUrl))),
                    const SizedBox(height: 16),
                    _buildSettingsItem(icon: Icons.description_outlined, title: "Terms of Service", sub: "Artisan agreement", col: Colors.orangeAccent, tap: () => launchUrl(Uri.parse(kTermsOfUseUrl))),
                    if (kDebugMode) ...[const SizedBox(height: 40), _buildDebugSection()],
                    const SizedBox(height: 60),
                    _buildFooter(),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140, pinned: true,
      backgroundColor: Colors.transparent, elevation: 0, centerTitle: true,
      leading: Center(child: _buildGlassIconButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context))),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text("COMMAND", style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 18, letterSpacing: 4)),
      ),
    );
  }

  Widget _buildUserInfoCard() {
    return ValueListenableBuilder<bool>(
      valueListenable: premiumListenable,
      builder: (context, isPro, _) => BotanicalGlassContainer(
        padding: const EdgeInsets.all(28),
        useOrganicShape: true,
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(radius: 30, backgroundColor: isPro ? AppColors.sunlightGold.withValues(alpha: 0.1) : Colors.white10, child: Icon(isPro ? Icons.auto_awesome : Icons.person_outline, color: isPro ? AppColors.sunlightGold : Colors.white24, size: 30)),
                const SizedBox(width: 20),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isPro ? "ELITE ARTISAN" : "STUDIO TRIAL", style: Theme.of(context).textTheme.titleLarge), Text(isPro ? "Full access active" : "Standard access tier", style: Theme.of(context).textTheme.bodyMedium)])),
              ],
            ),
            const SizedBox(height: 24),
            if (!isPro) _buildUpgradeBtn(),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).moveY(begin: 20, end: 0);
  }

  Widget _buildUserInfoCardWide() {
    return ValueListenableBuilder<bool>(
      valueListenable: premiumListenable,
      builder: (context, isPro, _) => BotanicalGlassContainer(
        padding: const EdgeInsets.all(40),
        useOrganicShape: true,
        child: Row(
          children: [
            CircleAvatar(radius: 40, backgroundColor: isPro ? AppColors.sunlightGold.withValues(alpha: 0.1) : Colors.white10, child: Icon(isPro ? Icons.auto_awesome : Icons.person_outline, color: isPro ? AppColors.sunlightGold : Colors.white24, size: 40)),
            const SizedBox(width: 32),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isPro ? "ELITE ARTISAN" : "STUDIO TRIAL", style: Theme.of(context).textTheme.displaySmall), Text(isPro ? "Premium generative access enabled" : "Standard experimental tier", style: Theme.of(context).textTheme.bodyLarge)])),
            if (!isPro) SizedBox(width: 250, child: _buildUpgradeBtn()),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).moveY(begin: 20, end: 0);
  }

  Widget _buildUpgradeBtn() {
    return GestureDetector(
      onTap: () => manageOrUpgrade(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16), width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Center(child: Text("UNLOCK FULL ACCESS", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2))),
      ),
    );
  }

  Widget _buildSettingsItem({required IconData icon, required String title, required String sub, required Color col, required VoidCallback tap}) {
    return GestureDetector(
      onTap: () { HapticFeedback.lightImpact(); tap(); },
      child: BotanicalGlassContainer(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: col.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: col, size: 22)),
            const SizedBox(width: 20),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16)), Text(sub, style: Theme.of(context).textTheme.bodyMedium)])),
            const Icon(Icons.chevron_right_rounded, color: Colors.white12),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).moveX(begin: 10, end: 0);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge),
    );
  }

  Widget _buildDebugSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("DEVELOPER LAB"),
        const SizedBox(height: 12),
        BotanicalGlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Laboratory Overrides", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)), Switch.adaptive(value: _devMode, activeTrackColor: AppColors.primary, onChanged: (v) async { await setDeveloperMode(v); setState(() => _devMode = v); })]),
              if (_devMode) ...[const Divider(height: 32, color: Colors.white10), _debugBtn("Inject 10 Credits", () => debugAddTokens(10)), _debugBtn("Force Elite Status", () => debugSetPremium(true)), _debugBtn("Reset Daily Quota", () => debugResetDailyUsage())],
            ],
          ),
        ),
      ],
    );
  }

  Widget _debugBtn(String label, VoidCallback action) {
    return CupertinoButton(padding: const EdgeInsets.symmetric(vertical: 10), onPressed: action, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)), const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white10)]));
  }

  Widget _buildGlassIconButton(IconData icon, VoidCallback tap) {
    return GestureDetector(onTap: tap, child: BotanicalGlassContainer(padding: EdgeInsets.zero, width: 50, height: 50, borderRadius: BorderRadius.circular(25), child: Center(child: Icon(icon, size: 18, color: Colors.white))));
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Text("GARDEN AI v1.2.9", style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white10)),
          const SizedBox(height: 8),
          Text("Constructed by Artisan Engineers", style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 10, fontStyle: FontStyle.italic)),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }

  void _showFeedback(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.white, content: Text(msg, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))));

  void _confirmClearData() {
    showCupertinoDialog(context: context, builder: (context) => CupertinoAlertDialog(title: const Text("PURGE LABORATORY?"), content: const Text("This will permanently incinerate your history and creative credits."), actions: [CupertinoDialogAction(child: const Text("Keep Data"), onPressed: () => Navigator.pop(context)), CupertinoDialogAction(isDestructiveAction: true, child: const Text("Destroy All"), onPressed: () async { await clearAllData(); if (mounted) { Navigator.pop(context); _showFeedback("Storage purified."); } })]));
  }
}
