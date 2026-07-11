# Firebase App Check + Crashlytics Setup

## App Check

### Already done:
- ✅ `firebase_app_check: ^0.3.2` added to pubspec.yaml
- ✅ Initialization code added to `lib/main.dart` with Play Integrity (Android) and App Attest (iOS)

### Required in Firebase Console:
1. Go to Firebase Console → Project Settings → App Check
2. Register your app for App Check
3. For Android: Enable Play Integrity as the provider
4. For iOS: Enable App Attest as the provider
5. Enforce App Check on Firestore and Auth (after testing in "report only" mode first)

### Required for iOS:
- Add the App Attest capability to your app in Xcode:
  - Open `ios/Runner.xcworkspace` in Xcode
  - Select the Runner target → Signing & Capabilities
  - Add capability → "App Attest"

### Required for Android:
- Ensure your app has the Play Integrity API enabled in Google Play Console
- No code changes needed beyond what's in main.dart

## Crashlytics

### Already done:
- ✅ `firebase_crashlytics: ^4.3.0` added to pubspec.yaml
- ✅ Error reporting initialization added to `lib/main.dart`
  - `FlutterError.onError` → records Flutter framework errors
  - `PlatformDispatcher.instance.onError` → records async/isolate errors

### Required for iOS (must be done in Xcode):
1. Open `ios/Runner.xcworkspace` in Xcode
2. Add a "Run Script" build phase to Runner target:
   - Shell: `/bin/sh`
   - Script: `"$PODS_ROOT/FirebaseCrashlytics/run"`
3. Add an "Input Files" entry:
   - `$(DWARF_DSYM_FOLDER_PATH)/$(DWARF_DSYM_FILE_NAME)/Contents/Resources/DWARF/$(TARGET_NAME)`
4. Add upload symbols for dSYM files:
   - Add a new "Run Script" phase with: `"$PODS_ROOT/FirebaseCrashlytics/upload-symbols"`
   - Input file: `$(DWARF_DSYM_FOLDER_PATH)/$(DWARF_DSYM_FILE_NAME)`

### Required for Android:
- No additional setup needed — the Flutter plugin handles it automatically
- Crashlytics is enabled by default when the package is included

### Testing:
- In debug mode, errors are printed to console AND sent to Crashlytics
- To test: throw an unhandled exception in the app and check the Crashlytics dashboard
- Note: Crashlytics may take 5-10 minutes to appear in the dashboard

## RevenueCat Webhook

### Already done:
- ✅ Cloud Function written at `functions/revenuecatWebhook.js`
- ✅ `functions/package.json` created with dependencies
- ✅ `savePremiumStatus()` doc comment updated to reference the webhook

### Required to deploy:
1. Install Node.js dependencies:
   ```bash
   cd functions && npm install
   ```
2. Set the webhook secret:
   ```bash
   firebase functions:secrets:set REVENUECAT_WEBHOOK_SECRET
   ```
3. Deploy the function:
   ```bash
   firebase deploy --only functions
   ```
4. In RevenueCat Dashboard → Project Settings → Webhooks:
   - Set the webhook URL to the deployed function URL
   - Set the Authorization header to `Bearer <your-secret>`
   - Select the events to send (INITIAL_PURCHASE, RENEWAL, CANCELLATION, REFUND, etc.)