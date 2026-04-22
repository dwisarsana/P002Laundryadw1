import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:garden_ai/core/constants/app_colors.dart';
import 'package:garden_ai/core/storage/storage_service.dart';
import 'package:garden_ai/core/utils/responsive.dart';
import 'package:garden_ai/features/result/result_screen.dart';
import 'package:garden_ai/widgets/nature_glass_container.dart';
import 'package:garden_ai/widgets/atmospheric_background.dart';
import 'dart:ui';
import 'dart:io';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _historyItems = [];
  bool _isLatestFirst = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    final history = StorageService().getHistory();
    history.sort((a, b) {
      final dateA = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return _isLatestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });
    setState(() { _historyItems = history; });
  }

  void _toggleSort() {
    setState(() { _isLatestFirst = !_isLatestFirst; });
    _loadHistory();
  }

  void _deleteItem(int index) {
    final item = _historyItems[index];
    if (item['id'] != null) StorageService().deleteHistoryItem(item['id']);
    setState(() { _historyItems.removeAt(index); });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(child: AtmosphericBackground()),
          RefreshIndicator(
            onRefresh: () async { _loadHistory(); await Future.delayed(800.ms); },
            color: AppColors.primary,
            backgroundColor: Colors.black,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(context),
                _historyItems.isEmpty ? SliverFillRemaining(child: _buildEmptyState()) : _buildAdaptiveGrid(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: Center(child: _buildGlassIconButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context))),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _buildGlassIconButton(_isLatestFirst ? Icons.south_rounded : Icons.north_rounded, _toggleSort),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text("ARCHIVE", style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 18, letterSpacing: 4)),
      ),
    );
  }

  Widget _buildAdaptiveGrid(BuildContext context) {
    final crossAxisCount = Responsive.isMobile(context) ? 1 : (Responsive.isTablet(context) ? 2 : 3);
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisExtent: 160,
          mainAxisSpacing: 24,
          crossAxisSpacing: 24,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = _historyItems[index];
          return _buildHistoryItem(index, item);
        }, childCount: _historyItems.length),
      ),
    );
  }

  Widget _buildHistoryItem(int index, Map<String, dynamic> item) {
    return Dismissible(
      key: Key(item['id'] ?? index.toString()),
      onDismissed: (_) => _deleteItem(index),
      direction: DismissDirection.endToStart,
      background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 24), decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(36)), child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent)),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(isFromHistory: true, prompt: item['prompt'] ?? '', resultUrl: item['imageUrl'] ?? '', originalImage: item['originalImagePath'] != null ? File(item['originalImagePath']) : null))),
        child: BotanicalGlassContainer(
          padding: EdgeInsets.zero,
          useOrganicShape: true,
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Hero(tag: 'history-${item['id']}', child: _buildThumbnail(item['imageUrl'])),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item['garden_style'] ?? 'STUDIO BOLD', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: -0.2), maxLines: 1),
                      const SizedBox(height: 4),
                      Text(item['timestamp']?.toString().split('T')[0] ?? 'RECENT', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ],
                  ),
                ),
              ),
              const Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.chevron_right_rounded, color: Colors.white12)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 80).ms).moveY(begin: 20, end: 0);
  }

  Widget _buildThumbnail(String? url) {
    if (url == null) return Container(color: Colors.white10);
    if (url.startsWith('data:image')) return Image.memory(base64Decode(url.split(',').last), fit: BoxFit.cover, height: double.infinity);
    if (url.startsWith('assets/')) return Image.asset(url, fit: BoxFit.cover, height: double.infinity);
    return Image.network(url, fit: BoxFit.cover, height: double.infinity, loadingBuilder: (_, child, prog) => prog == null ? child : const Center(child: CupertinoActivityIndicator(color: Colors.white10)));
  }

  Widget _buildGlassIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: BotanicalGlassContainer(
        padding: EdgeInsets.zero,
        width: 50, height: 50, borderRadius: BorderRadius.circular(25),
        child: Center(child: Icon(icon, size: 20, color: Colors.white)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome_mosaic_rounded, size: 80, color: Colors.white12).animate(onPlay: (c) => c.repeat(reverse: true)).scale(duration: 3.seconds),
          const SizedBox(height: 40),
          Text("ARCHIVE VOID", style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 8),
          Text("Your studio vision is waiting to be captured.", style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
