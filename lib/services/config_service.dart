import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized configuration service
/// Loads environment variables from .env file via flutter_dotenv
class ConfigService {
  static final ConfigService _instance = ConfigService._();
  factory ConfigService() => _instance;
  ConfigService._();

  final bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // RevenueCat
  String get revenueCatApiKey {
    final envKey = dotenv.env['REVENUECAT_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      return envKey;
    }
    return 'test_wnODXgMmBjLLoSvmaJVHDaHfgEt';
  }

  // Firebase (optional - if not set, uses platform-specific config files)
  String? get firebaseApiKey => _getEnv('FIREBASE_API_KEY');
  String? get firebaseAuthDomain => _getEnv('FIREBASE_AUTH_DOMAIN');
  String? get firebaseProjectId => _getEnv('FIREBASE_PROJECT_ID');
  String? get firebaseStorageBucket => _getEnv('FIREBASE_STORAGE_BUCKET');
  String? get firebaseMessagingSenderId => _getEnv('FIREBASE_MESSAGING_SENDER_ID');
  String? get firebaseAppId => _getEnv('FIREBASE_APP_ID');

  // iOS specific
  String? get iosReverseClientId => _getEnv('IOS_REVERSE_CLIENT_ID');

  // Android specific
  String? get androidClientId => _getEnv('ANDROID_CLIENT_ID');

  /// Get environment variable, returns null if not found
  String? _getEnv(String key) {
    final value = dotenv.env[key];
    if (value != null && value.isNotEmpty) {
      return value;
    }
    return null;
  }

  /// Check if we should use env-based Firebase config
  bool get useEnvFirebaseConfig =>
      firebaseApiKey != null &&
      firebaseApiKey!.isNotEmpty &&
      firebaseProjectId != null &&
      firebaseProjectId!.isNotEmpty;

  /// Check if running in debug mode
  bool get isDebug => kDebugMode;
}
