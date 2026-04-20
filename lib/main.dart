import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/habit_provider.dart';
import 'providers/user_provider.dart';
import 'providers/quest_chain_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';
import 'services/widget_service.dart';
import 'screens/home_screen.dart';
import 'screens/quest_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'main_navigation.dart';
import 'theme/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Initialize notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Initialize widget service
  await WidgetService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => QuestChainProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const QuestUpApp(),
    ),
  );
}

class QuestUpApp extends StatelessWidget {
  const QuestUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    
    return MaterialApp(
      title: 'QuestUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
        brightness: themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
        colorSchemeSeed: AppColors.limeGreen,
        scaffoldBackgroundColor: themeProvider.isDarkMode 
            ? AppColors.backgroundDark 
            : AppColors.backgroundLight,
        appBarTheme: AppBarTheme(
          backgroundColor: themeProvider.isDarkMode 
              ? AppColors.backgroundDark 
              : AppColors.backgroundLight,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: themeProvider.isDarkMode 
                ? AppColors.textPrimaryDark 
                : AppColors.textPrimaryLight,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(
            color: themeProvider.isDarkMode 
                ? AppColors.textPrimaryDark 
                : AppColors.textPrimaryLight,
          ),
        ),
        cardTheme: CardThemeData(
          color: themeProvider.isDarkMode 
              ? AppColors.cardBackgroundDark 
              : AppColors.cardBackgroundLight,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: themeProvider.isDarkMode 
              ? AppColors.cardBackgroundDark 
              : AppColors.cardBackgroundLight,
          selectedItemColor: AppColors.limeGreen,
          unselectedItemColor: themeProvider.isDarkMode 
              ? AppColors.textSecondaryDark 
              : AppColors.textSecondaryLight,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.limeGreen,
            foregroundColor: AppColors.textPrimaryLight,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.limeGreen,
            side: const BorderSide(color: AppColors.limeGreen),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.limeGreen,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.cardBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.limeGreen, width: 2),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceDark,
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      home: const OnboardingGate(),
    );
  }
}

class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user = userProvider.user;
        
        // Check if this is a returning user
        final isNewUser = user.totalXpEarned == 0 && 
                          user.achievements.isEmpty && 
                          user.totalQuestsCompleted == 0;
        
        if (isNewUser) {
          return const OnboardingScreen();
        }
        
        return const MainNavigation();
      },
    );
  }
}
