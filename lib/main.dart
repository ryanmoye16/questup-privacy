
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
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
import 'router.dart';

/// Global references for debugging/testing via Dart VM evaluate.
/// Only accessible in debug mode to avoid leaking state in release builds.
/// These are set in main() after the providers are created.
UserProvider? debugUserProvider;
HabitProvider? debugHabitProvider;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Each service init is wrapped so a single failure (e.g. missing
  // Firebase/RevenueCat config on a fresh clone) cannot prevent the
  // app from ever rendering the onboarding screen.

  // Load environment variables (non-fatal if .env is missing).
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('dotenv.load failed (continuing without it): $e');
  }

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Initialize Firebase and cloud sync (internal try/catch, logs and
  // continues if Firebase isn't configured).
  try {
    await CloudSyncService.initialize();
  } catch (e) {
    debugPrint('CloudSyncService init failed: $e');
  }

  // Initialize Firebase App Check for device attestation.
  // Adds a defense layer beyond Firestore rules — rejects requests from
  // non-app clients even if they have the API key.
  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.playIntegrity,
      appleProvider: AppleProvider.appAttest,
    );
  } catch (e) {
    debugPrint('FirebaseAppCheck init failed: $e');
  }

  // Initialize Crashlytics for crash reporting in release mode.
  // All uncaught errors are automatically reported. In debug mode,
  // errors are printed to console instead.
  try {
    FlutterError.onError = (FlutterErrorDetails details) {
      FirebaseCrashlytics.instance.recordFlutterError(details);
      FlutterError.presentError(details);
    };
    // Report errors outside Flutter's error zone (async zones, isolates)
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Crashlytics init failed: $e');
  }

  // Initialize RevenueCat (IAP). May throw on unsupported platforms
  // or when the API key is missing — log and continue in degraded mode.
  try {
    await RevenueCatService.initialize();
  } catch (e) {
    debugPrint('RevenueCatService init failed: $e');
  }

  // Initialize notifications (mobile only)
  if (!kIsWeb) {
    try {
      final reminderService = ReminderService();
      await reminderService.initialize();
      await reminderService.requestPermissions();
    } catch (e) {
      debugPrint('ReminderService init failed: $e');
    }
  }

  // Initialize ThemeProvider and load saved preferences
  final themeProvider = ThemeProvider();
  try {
    await themeProvider.init();
  } catch (e) {
    debugPrint('ThemeProvider init failed: $e');
  }

  // Initialize PremiumService (loads cache, then syncs from cloud)
  final premiumService = PremiumService();
  try {
    await premiumService.init();
  } catch (e) {
    debugPrint('PremiumService init failed: $e');
  }

  // Initialize HabitProvider and reschedule any active habit reminders
  final habitProvider = HabitProvider();
  try {
    await habitProvider.waitForLoad();
    if (!kIsWeb) {
      await HabitProvider.rescheduleAllReminders(habitProvider.habits);
    }
  } catch (e) {
    debugPrint('HabitProvider init failed: $e');
  }

  // Initialize UserProvider
  final userProvider = UserProvider();

  if (kDebugMode) {
    // Set debug globals for VM service access
    debugUserProvider = userProvider;
    debugHabitProvider = habitProvider;
  }

  // Initialize AccountabilityService and wire it to premium status
  final accountabilityService = AccountabilityService();
  try {
    accountabilityService.watchPremium(premiumService);
  } catch (e) {
    debugPrint('AccountabilityService init failed: $e');
  }

  // Initialize SoundService for audio feedback
  try {
    SoundService().initialize();
  } catch (e) {
    debugPrint('SoundService init failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: habitProvider),
        ChangeNotifierProvider.value(value: userProvider),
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
    CloudSyncService.dispose();
    WidgetService.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only dispose when the process is actually being torn down (`detached`).
    // Doing this on `paused` is too aggressive — it fires every time the
    // user switches apps, pulls down notifications, or gets a phone call,
    // and would cancel the auth listener such that cross-device sign-out
    // and token refreshes aren't detected until the next cold start.
    if (state == AppLifecycleState.detached) {
      CloudSyncService.dispose();
      WidgetService.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp.router(
          title: 'QuestUp',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          routerConfig: appRouter,
        );
      },
    );
  }
}
