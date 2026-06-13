import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';
import '../constants/storage_keys.dart';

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
    _isDarkMode = prefs.getBool(StorageKeys.darkMode) ?? false;
    _selectedTheme = prefs.getString(StorageKeys.selectedTheme) ?? 'epic';
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageKeys.darkMode, _isDarkMode);
    SystemChrome.setSystemUIOverlayStyle(
      _isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: AppColors.obsidianDark,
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
    await prefs.setString(StorageKeys.selectedTheme, theme);
    notifyListeners();
  }

// Get theme colors based on selected theme
  _ThemeColors _getThemeColors(String theme, bool isDark) {
    switch (theme) {
      case 'midnight':
        return _ThemeColors(
          primary: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED), // purpleLight/royalPurple
          secondary: isDark ? const Color(0xFF60A5FA) : const Color(0xFF3B82F6), // blue
          tertiary: isDark ? const Color(0xFF34D399) : const Color(0xFF10B981), // emerald
          background: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
          surface: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF),
          onPrimary: isDark ? const Color(0xFF0F172A) : Colors.white,
          onSurface: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
          onSurfaceSecondary: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        );
      case 'forest':
        return _ThemeColors(
          primary: isDark ? const Color(0xFF34D399) : const Color(0xFF10B981), // emerald
          secondary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B), // amber
          tertiary: isDark ? const Color(0xFFF87171) : const Color(0xFFEF4444), // red
          background: isDark ? const Color(0xFF1A1C1A) : const Color(0xFFF5F7F5),
          surface: isDark ? const Color(0xFF262926) : const Color(0xFFFFFFFF),
          onPrimary: isDark ? const Color(0xFF1A1C1A) : Colors.white,
          onSurface: isDark ? const Color(0xFFE5E7E5) : const Color(0xFF1A2E1A),
          onSurfaceSecondary: isDark ? const Color(0xFF9CA3A9) : const Color(0xFF6B7280),
        );
      default:
        // Epic Forge theme (default gold/purple/emerald)
        return _ThemeColors(
          primary: isDark ? AppColors.goldLight : AppColors.goldPrimary,
          secondary: isDark ? AppColors.purpleLight : AppColors.royalPurple,
          tertiary: isDark ? AppColors.emeraldLight : AppColors.emerald,
          background: isDark ? AppColors.obsidianDark : AppColors.parchmentLight,
          surface: isDark ? AppColors.obsidianCard : AppColors.parchmentCardLight,
          onPrimary: isDark ? AppColors.obsidianDark : AppColors.textDark,
          onSurface: isDark ? AppColors.textLightPrimary : AppColors.textDark,
          onSurfaceSecondary: isDark ? AppColors.textLightSecondary : AppColors.textMedium,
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