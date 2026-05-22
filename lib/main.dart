
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'providers/habit_provider.dart';
import 'providers/user_provider.dart';
import 'providers/quest_chain_provider.dart';
import 'providers/theme_provider.dart';
import 'services/reminder_service.dart';
import 'services/accountability_service.dart';
import 'services/cloud_sync_service.dart';
import 'services/premium_service.dart';
import 'services/revenuecat_service.dart';
import 'services/season_service.dart';
import 'services/widget_service.dart';
import 'services/sound_service.dart';
import 'screens/onboarding_screen.dart';
import 'main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: '.env');
  
  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Initialize Firebase and cloud sync first
  CloudSyncService.initialize();

  // Initialize RevenueCat (IAP) — after Firebase so we have a user ID to associate purchases with
  await RevenueCatService.initialize();

  // Initialize notifications (mobile only)
  if (!kIsWeb) {
    final reminderService = ReminderService();
    await reminderService.initialize();
    await reminderService.requestPermissions();
  }

  // Initialize ThemeProvider and load saved preferences
  final themeProvider = ThemeProvider();
  await themeProvider.init();

  // Initialize PremiumService (loads cache, then syncs from cloud)
  final premiumService = PremiumService();
  await premiumService.init();

  // Initialize HabitProvider and reschedule any active habit reminders
  final habitProvider = HabitProvider();
  await habitProvider.waitForLoad(); // Wait for habits to load before rescheduling
  if (!kIsWeb) {
    await HabitProvider.rescheduleAllReminders(habitProvider.habits);
  }

  // Initialize AccountabilityService and wire it to premium status
  final accountabilityService = AccountabilityService();
  accountabilityService.watchPremium(premiumService);

  // Initialize SoundService for audio feedback
  SoundService().initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: habitProvider),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => QuestChainProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: premiumService),
        ChangeNotifierProvider.value(value: accountabilityService),
        ChangeNotifierProvider(create: (_) => SeasonService()..init()),
      ],
      child: const QuestUpApp(),
    ),
  );
}

class QuestUpApp extends StatefulWidget {
  const QuestUpApp({super.key});

  @override
  State<QuestUpApp> createState() => _QuestUpAppState();
}

class _QuestUpAppState extends State<QuestUpApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Register lifecycle observer to dispose subscriptions on app termination
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Clean up StreamSubscriptions when the app widget is disposed
    // This is the proper place to ensure singleton services release their subscriptions
    CloudSyncService.dispose();
    WidgetService.dispose();
    PremiumService().dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle app lifecycle changes - dispose on termination or paused state
    if (state == AppLifecycleState.detached || 
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Clean up subscriptions when app goes to background or is terminated
      CloudSyncService.dispose();
      WidgetService.dispose();
      // Note: PremiumService dispose is handled in its own dispose() as it extends ChangeNotifier
      // and is managed by the provider framework
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Consumer<UserProvider>(
          builder: (context, userProvider, _) {
            // Show onboarding only if user hasn't completed it
            final showOnboarding = !userProvider.hasCompletedOnboarding;
            
            return MaterialApp(
              title: 'QuestUp',
              debugShowCheckedModeBanner: false,
              theme: themeProvider.lightTheme,
              darkTheme: themeProvider.darkTheme,
              themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
              home: showOnboarding 
                  ? const OnboardingScreen() 
                  : const MainNavigation(),
            );
          },
        );
      },
    );
  }
}
