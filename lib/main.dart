import 'package:finvanso/core/providers/theme_provider.dart';
import 'package:finvanso/core/services/backup_service.dart';
import 'package:finvanso/core/services/firestore_backup_store.dart';
import 'package:finvanso/core/views/screens/landingscreens/splashscreen.dart';
import 'package:finvanso/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Enable cloud backup/restore (scoped per user UID by security rules).
    BackupService.instance.cloud = FirestoreBackupStore();
  } catch (e) {
    // App still runs fully offline; only cloud backup stays disabled.
    debugPrint('Firebase init failed: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<MyAppState>();

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final ThemeProvider themeProvider = ThemeProvider();

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    await themeProvider.loadTheme();
    setState(() {});
  }

  Future<void> toggleTheme() async {
    await themeProvider.toggleTheme();
    setState(() {});
  }

  Future<void> setDarkMode(bool isDark) async {
    await themeProvider.setDarkMode(isDark);
    setState(() {});
  }

  bool get isDarkMode => themeProvider.isDarkMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Finvanso",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        primaryColor: const Color(0xFF6366F1),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF8B5CF6),
          surface: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        primaryColor: const Color(0xFF6366F1),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF8B5CF6),
          surface: Color(0xFF1A1A1A),
        ),
      ),
      themeMode: themeProvider.themeMode,
      home: const Splashscreen(),
    );
  }
}