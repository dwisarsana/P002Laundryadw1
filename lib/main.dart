import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:garden_ai/core/storage/storage_service.dart';
import 'package:garden_ai/core/theme/app_theme.dart';
import 'package:garden_ai/features/splash/splash_screen.dart';
import 'package:garden_ai/src/constant.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storage
  await StorageService().init();

  // Initialize RevenueCat
  try {
    await initRevenueCat();
  } catch (e) {
    debugPrint('❌ RevenueCat init error: $e');
  }

  // Set System UI Overlay Style (Transparent Status Bar)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const GardenAIApp());
}

class GardenAIApp extends StatefulWidget {
  const GardenAIApp({super.key});

  @override
  State<GardenAIApp> createState() => _GardenAIAppState();
}

class _GardenAIAppState extends State<GardenAIApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  void _loadTheme() {
    final isDark = StorageService().getBool(StorageService.keyThemeMode) ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Garden AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme, // Use Dark as primary
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Enforce Dark
      home: const SplashScreen(),
    );
  }
}
