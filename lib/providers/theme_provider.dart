import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class _ThemeColors {
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color background;
  final Color surface;
  final Color onPrimary;
  final Color onSurface;
  final Color onSurfaceSecondary;

  _ThemeColors({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.background,
    required this.surface,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceSecondary,
  });
}

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _initialized = false;
  String _selectedTheme = 'epic'; // 'epic', 'midnight', 'forest'

  bool get isDarkMode => _isDarkMode;
  bool get initialized => _initialized;
  String get selectedTheme => _selectedTheme;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark_mode') ?? false;
    _selectedTheme = prefs.getString('selected_theme') ?? 'epic';
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    SystemChrome.setSystemUIOverlayStyle(
      _isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: AppColors.parchmentDark,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: AppColors.parchmentLight,
            ),
    );
    notifyListeners();
  }

  Future<void> selectTheme(String theme) async {
    _selectedTheme = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_theme', theme);
    notifyListeners();
  }

  // Get theme colors based on selected theme
  _ThemeColors _getThemeColors(String theme, bool isDark) {
    switch (theme) {
      case 'midnight':
        return _ThemeColors(
          primary: isDark ? const Color(0xFF9F7AEA) : const Color(0xFF6B46C1),
          secondary: isDark ? const Color(0xFF667EEA) : const Color(0xFF5A67D8),
          tertiary: isDark ? const Color(0xFF4FD1C5) : const Color(0xFF38B2AC),
          background: isDark ? const Color(0xFF1A1A2E) : const Color(0xFFF7FAFC),
          surface: isDark ? const Color(0xFF2D2D44) : const Color(0xFFFFFFFF),
          onPrimary: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          onSurface: isDark ? const Color(0xFFF7FAFC) : const Color(0xFF1A202C),
          onSurfaceSecondary: isDark ? const Color(0xFFCBD5E0) : const Color(0xFF718096),
        );
      case 'forest':
        return _ThemeColors(
          primary: isDark ? const Color(0xFF68D391) : const Color(0xFF38A169),
          secondary: isDark ? const Color(0xFFFFB347) : const Color(0xFFED8936),
          tertiary: isDark ? const Color(0xFFFC8181) : const Color(0xFFE53E3E),
          background: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFAF5F0),
          surface: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFFFFF),
          onPrimary: isDark ? const Color(0xFF1C1C1C) : Colors.white,
          onSurface: isDark ? const Color(0xFFFAF5F0) : const Color(0xFF2D3748),
          onSurfaceSecondary: isDark ? const Color(0xFF9AE6B4) : const Color(0xFF718096),
        );
      default:
        // Epic theme (default gold/purple)
        return _ThemeColors(
          primary: isDark ? AppColors.goldLight : AppColors.goldPrimary,
          secondary: isDark ? AppColors.purpleLight : AppColors.royalPurple,
          tertiary: isDark ? AppColors.emeraldLight : AppColors.emerald,
          background: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
          surface: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          onPrimary: isDark ? AppColors.parchmentDark : AppColors.textWarmDark,
          onSurface: isDark ? AppColors.textWarmLight : AppColors.textWarmDark,
          onSurfaceSecondary: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
        );
    }
  }

  ThemeData get lightTheme => _buildTheme(false);
  ThemeData get darkTheme => _buildTheme(true);

  ThemeData _buildTheme(bool isDark) {
    final colors = _getThemeColors(_selectedTheme, isDark);
    final primaryColor = colors.primary;
    final secondaryColor = colors.secondary;
    final tertiaryColor = colors.tertiary;
    final backgroundColor = colors.background;
    final surfaceColor = colors.surface;
    final onPrimaryColor = colors.onPrimary;
    final onSurfaceColor = colors.onSurface;
    final onSurfaceSecondaryColor = colors.onSurfaceSecondary;

    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primaryColor,
        onPrimary: onPrimaryColor,
        secondary: secondaryColor,
        onSecondary: Colors.white,
        tertiary: tertiaryColor,
        onTertiary: Colors.white,
        surface: surfaceColor,
        onSurface: onSurfaceColor,
        error: AppColors.error,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: onSurfaceColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: onSurfaceColor,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: primaryColor),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: primaryColor.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: primaryColor.withValues(alpha: 0.15),
        thickness: 1,
        space: 1,
      ),
      textTheme: _buildTextTheme(
        onSurfaceColor,
        onSurfaceSecondaryColor,
        onSurfaceSecondaryColor.withValues(alpha: 0.7),
      ),
      iconTheme: IconThemeData(
        color: primaryColor,
        size: 24,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          elevation: 2,
          shadowColor: primaryColor.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: secondaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryColor.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryColor.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        hintStyle: TextStyle(color: onSurfaceSecondaryColor),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceColor,
        contentTextStyle: TextStyle(color: onSurfaceColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  TextTheme _buildTextTheme(Color primary, Color secondary, Color tertiary) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.bold, color: primary, letterSpacing: -1),
      displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: primary, letterSpacing: -0.5),
      displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: primary, letterSpacing: -0.5),
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primary, letterSpacing: -0.5),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary, letterSpacing: -0.5),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primary),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: primary, letterSpacing: -0.5),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: primary, letterSpacing: 0.15),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primary, letterSpacing: 0.1),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: primary, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: secondary, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: tertiary, height: 1.3),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 0.5),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: secondary, letterSpacing: 0.5),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: tertiary, letterSpacing: 0.5),
    );
  }
}