import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundry_ai/core/storage/storage_service.dart';
import 'package:laundry_ai/core/theme/app_theme.dart';
import 'package:laundry_ai/features/splash/splash_screen.dart';
import 'package:laundry_ai/src/constant.dart';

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

  runApp(const LaundryAIApp());
}

class LaundryAIApp extends StatefulWidget {
  const LaundryAIApp({super.key});

  @override
  State<LaundryAIApp> createState() => _LaundryAIAppState();
}

class _LaundryAIAppState extends State<LaundryAIApp> {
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
      title: 'Laundry AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Use Light as primary
      darkTheme: AppTheme.lightTheme,
      themeMode: ThemeMode.light, // Enforce Light
      home: const SplashScreen(),
    );
  }
}
