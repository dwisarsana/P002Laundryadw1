// lib/features/onboarding/onboarding_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garden_ai/core/constants/app_colors.dart';
import 'package:garden_ai/widgets/nature_glass_container.dart';
import 'package:garden_ai/widgets/atmospheric_background.dart';
import '../home/home_screen.dart';
import '../../src/constant.dart' show openPaywallFromUserAction;
import 'dart:ui';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pg = PageController();
  int _page = 0;
  final TextEditingController _nameCtl = TextEditingController();
  bool _isFinalizing = false;

  final List<_Question> _questions = [
    _Question(keyName: 'q_type', title: 'Where\'s your garden?', sub: 'We\'ll tailor AI designs to fit your specific space.', icon: Icons.home_work_rounded, options: [
      _Option('Backyard Oasis', Icons.deck_rounded),
      _Option('Front Yard', Icons.bungalow_rounded),
      _Option('Terrace / Patio', Icons.window_rounded),
      _Option('Balcony Garden', Icons.balcony_rounded),
      _Option('Rooftop Lounge', Icons.nightlight_round),
    ]),
    _Question(keyName: 'q_goal', title: 'Design Goal?', sub: 'How would you like to transform your outdoor space?', icon: Icons.lightbulb_outline_rounded, options: [
      _Option('Serene Sanctuary', Icons.spa_rounded),
      _Option('Entertainment Hub', Icons.celebration_rounded),
      _Option('Modern Minimalist', Icons.palette_outlined),
      _Option('English Countryside', Icons.filter_vintage_rounded),
      _Option('Tropical Paradise', Icons.nature_rounded),
    ]),
    _Question(keyName: 'q_style', title: 'Choose your style', sub: 'Pick the aesthetic that excites you most.', icon: Icons.brush_rounded, options: [
      _Option('Zen sanctuary', Icons.self_improvement_rounded),
      _Option('Desert Modern', Icons.wb_sunny_rounded),
      _Option('Mediterranean', Icons.waves_rounded),
      _Option('Sustainable Native', Icons.eco_rounded),
      _Option('Industrial Garden', Icons.factory_rounded),
    ]),
    _Question(keyName: 'q_budget', title: 'Estimated budget?', sub: 'We\'ll suggest designs within your range.', icon: Icons.account_balance_wallet_rounded, options: [
      _Option('Under \$2k', Icons.savings_rounded),
      _Option('\$2k – \$10k', Icons.credit_card_rounded),
      _Option('\$10k – \$30k', Icons.trending_up_rounded),
      _Option('\$30k+', Icons.workspace_premium_rounded),
      _Option('Just exploring', Icons.search_rounded),
    ]),
    _Question(keyName: 'q_timeline', title: 'Starting time?', sub: 'We\'ll help you prepare at the right pace.', icon: Icons.calendar_month_rounded, options: [
      _Option('Within 1 month', Icons.flash_on_rounded),
      _Option('1 – 3 months', Icons.timelapse_rounded),
      _Option('3 – 6 months', Icons.schedule_rounded),
      _Option('6+ months away', Icons.hourglass_empty_rounded),
      _Option('No plans yet', Icons.explore_rounded),
    ]),
    _Question(keyName: 'q_pain', title: 'Biggest challenge?', sub: 'We\'ll focus on solving this for you.', icon: Icons.warning_amber_rounded, options: [
      _Option('Lack of privacy', Icons.visibility_off_rounded),
      _Option('Hard to maintain', Icons.hardware_rounded),
      _Option('Poor drainage', Icons.water_drop_rounded),
      _Option('Outdated layout', Icons.swap_horiz_rounded),
      _Option('Boring landscape', Icons.brush_rounded),
    ]),
    _Question(keyName: 'q_usage', title: 'How do you use it?', sub: 'Helps us design for your lifestyle.', icon: Icons.family_restroom_rounded, options: [
      _Option('Quiet Solitude', Icons.self_improvement_rounded),
      _Option('Social Gatherings', Icons.groups_rounded),
      _Option('Family Play Area', Icons.child_care_rounded),
      _Option('Cooking & Dining', Icons.restaurant_rounded),
      _Option('Gardening Hobby', Icons.grass_rounded),
    ]),
  ];

  final Map<String, int> _answers = {};
  int get _totalPages => 2 + _questions.length;
  bool get _onLastQuestion => _page == (_totalPages - 1);

  @override
  void initState() {
    super.initState();
    _preloadName();
  }

  Future<void> _preloadName() async {
    final p = await SharedPreferences.getInstance();
    final existing = p.getString('user_name');
    if (existing != null && existing.isNotEmpty) _nameCtl.text = existing;
  }

  Future<void> _finish() async {
    setState(() => _isFinalizing = true);
    await Future.delayed(2.seconds);
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarding_done', true);
    await p.setString('user_name', _nameCtl.text.trim());
    for (final entry in _answers.entries) await p.setInt('onboard_${entry.key}', entry.value);
    
    if (!mounted) return;
    await openPaywallFromUserAction(context);
    await p.setBool('has_seen_onboarding_paywall', true);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(CupertinoPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  void _next() {
    if (_onLastQuestion) { _finish(); } 
    else { _pg.nextPage(duration: 500.ms, curve: Curves.easeInOutCubic); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: PageView.builder(
                    controller: _pg,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _page = i),
                    itemCount: _totalPages,
                    itemBuilder: (_, idx) {
                      if (idx == 0) return const _IntroPage();
                      if (idx == 1) return _NamePage(controller: _nameCtl);
                      final q = _questions[idx - 2];
                      return _QuestionPage(
                        question: q, 
                        idx: idx - 1, 
                        total: _questions.length, 
                        selection: _answers[q.keyName], 
                        onSelect: (i) { setState(() => _answers[q.keyName] = i); Future.delayed(300.ms, _next); }
                      );
                    },
                  ),
                ),
                _buildFooter(),
              ],
            ),
          ),
          if (_isFinalizing) _buildFinalizingOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("GARDEN AI", style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 4)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
            child: Text("${_page + 1} / $_totalPages", style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final canContinue = _page == 0 || (_page == 1 ? _nameCtl.text.isNotEmpty : _answers[_questions[_page - 2].keyName] != null);
    if (_page == 0 || _page == 1) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: GestureDetector(
          onTap: canContinue ? _next : null,
          child: BotanicalGlassContainer(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text(_page == 0 ? "START JOURNEY" : "CONTINUE", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2))),
          ),
        ),
      );
    }
    return const SizedBox(height: 20);
  }

  Widget _buildFinalizingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.9),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CupertinoActivityIndicator(color: AppColors.primary, radius: 20),
              const SizedBox(height: 32),
              Text("CONSTRUCTING STUDIO", style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BotanicalGlassContainer(
            padding: EdgeInsets.zero,
            useOrganicShape: true,
            child: Image.asset('assets/images/Garden_Modifiers.jpeg', fit: BoxFit.cover, height: 200, width: 200),
          ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 48),
          Text("CULTIVATE\nVISION", style: Theme.of(context).textTheme.displayLarge, textAlign: TextAlign.center).animate().fadeIn(delay: 300.ms).moveY(begin: 20, end: 0),
          const SizedBox(height: 20),
          Text("Revolutionize your outdoor architecture with generative artificial intelligence.", style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }
}

class _NamePage extends StatelessWidget {
  final TextEditingController controller;
  const _NamePage({required this.controller});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("ARTISAN NAME?", style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 12),
          Text("Your studio profile is being initialized.", style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 40),
          BotanicalGlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter Name", hintStyle: TextStyle(color: Colors.white24)),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  final _Question question;
  final int idx, total;
  final int? selection;
  final ValueChanged<int> onSelect;
  const _QuestionPage({required this.question, required this.idx, required this.total, required this.selection, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("STEP $idx", style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.primary)),
          const SizedBox(height: 12),
          Text(question.title, style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(question.sub, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 40),
          ...List.generate(question.options.length, (i) {
            final opt = question.options[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: BotanicalGlassContainer(
                  isSelected: selection == i,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(opt.icon, color: selection == i ? AppColors.primary : Colors.white24, size: 20),
                      const SizedBox(width: 16),
                      Expanded(child: Text(opt.label, style: TextStyle(color: selection == i ? Colors.white : Colors.white60, fontWeight: FontWeight.bold))),
                      if (selection == i) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Option { final String label; final IconData icon; const _Option(this.label, this.icon); }
class _Question { final String keyName, title, sub; final IconData icon; final List<_Option> options; const _Question({required this.keyName, required this.title, required this.sub, required this.icon, required this.options}); }
