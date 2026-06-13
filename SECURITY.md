# Security

## Status of secrets in this repository

The following items were committed to git history **before** the deep-audit
cleanup (2026-06-12). They remain in the historical record of every clone and
fork, even though they have been removed from tracking on the
`cleanup/deep-audit` branch.

**Treat the following as compromised and rotate before any public release:**

1. **Android release signing keystore password** — committed in
   `android/app/build.gradle.kts` as `storePassword = "questup123"` and
   `keyPassword = "questup123"`. Anyone with the `.jks` file (which is itself
   not in the repo) could sign updates as the QuestUp publisher.
2. **Firebase API keys and OAuth client IDs** — `android/app/google-services.json`
   and `ios/Runner/GoogleService-Info.plist` were tracked. The public API keys
   for `questup-6ede2` (project `55992580618`) are exposed, along with the
   Google sign-in `REVERSED_CLIENT_ID`.
3. **RevenueCat API key** — set in `.env` as `REVENUECAT_API_KEY`. The current
   value is a public Google Play key (the `goog_` prefix) and is intentionally
   shipped in the binary, but private keys must not be added to `.env` because
   `flutter_dotenv` bundles `.env` as a Flutter asset compiled into the APK/IPA.

### Required actions before a public release

- [ ] Rotate the Android signing keystore + alias + passwords and update the
      Play Store upload key.
- [ ] Regenerate Firebase API keys in the Firebase Console with bundle ID and
      SHA-1 restrictions.
- [ ] Rewrite git history (e.g. `git filter-repo`) to remove
      `google-services.json` and `GoogleService-Info.plist`, then force-push.
- [ ] Audit Firestore data for any data created with the old anonymous UIDs.
- [ ] Add `firebase_app_check` with Play Integrity (Android) and DeviceCheck
      (iOS) to bind the backend to attested binaries.

## Defenses in place on this branch

- `.gitignore` now uses `**/` globs and explicitly excludes Firebase configs,
  keystores, `local.properties`, and `.gradle/` build artifacts.
- The three previously-tracked Firebase config files and `local.properties` are
  untracked via `git rm --cached`. They are still in history.
- `firestore.rules` was tightened:
  - Client can no longer write `premium`, `premiumPurchaseType`, or
    `premiumSince` on their user document. Premium status must be written by
    the server (RevenueCat webhook or Cloud Function).
  - `users_by_email` and `pending_buddy_invites` are no longer world-readable;
    access is restricted to the addressee.
- Android `allowBackup="false"` plus `backup_rules.xml` and
  `data_extraction_rules.xml` prevent SharedPreferences (user profile, habits,
  premium cache) from being included in Google Drive backups or device
  transfer.
- RevenueCat `setLogLevel` is gated on `kDebugMode` to avoid logging purchase
  events in release builds.

## Local-only secrets

- `REVENUECAT_API_KEY` lives in `.env` (which is bundled into the binary as a
  Flutter asset by `flutter_dotenv`). Only the public `goog_…` / `test_…` keys
  are safe here. **Never add private server keys to `.env`.**
- The fallback in `lib/services/revenuecat_service.dart` now fails fast if
  `REVENUECAT_API_KEY` is missing — there is no longer a hardcoded test key.
