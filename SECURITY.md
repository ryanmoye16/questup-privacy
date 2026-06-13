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
      Play Store upload key. After rotation, set `QUESTUP_STORE_PASSWORD` and
      `QUESTUP_KEY_PASSWORD` env vars (or `~/.gradle/gradle.properties`).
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
- `android/app/build.gradle.kts` reads the release signing password from
  `QUESTUP_STORE_PASSWORD` / `QUESTUP_KEY_PASSWORD` (gradle property or env
  var) with a dev-only literal fallback. The literal still ships in source
  until the keystore is rotated; the previous version had no fallback
  mechanism at all.
- `firestore.rules` was tightened:
  - Client can no longer write `premium`, `premiumPurchaseType`, or
    `premiumSince` on their user document. Premium status must be written by
    the server (RevenueCat webhook or Cloud Function).
  - `users_by_email` and `pending_buddy_invites` are no longer world-readable;
    access is restricted to the addressee.
  - `pending_buddy_invites/create` requires the writer's verified email to
    match the doc id — a verified user can no longer spam invites to other
    people's inboxes.
- Android `allowBackup="false"` plus `backup_rules.xml` and
  `data_extraction_rules.xml` prevent SharedPreferences (user profile, habits,
  premium cache) from being included in Google Drive backups or device
  transfer.
- RevenueCat `setLogLevel` is gated on `kDebugMode` to avoid logging purchase
  events in release builds.
- `CloudSyncService.signOut()` now wipes all local SharedPreferences (user
  profile, habits, premium status, settings, widget cache) so the next user
  on the same device doesn't inherit the previous user's data.
- `_saveUser` uses `DateTime.now().toUtc()` for the `updatedAt` timestamp so
  it can be compared apples-to-apples with Firestore's
  `FieldValue.serverTimestamp()` (which is always UTC). A skewed device
  clock previously caused silent data loss on `loadFromCloud`.
- CSV export defends against formula injection (Excel/Sheets interpreting
  a cell starting with `=`, `+`, `-`, `@`, `\t`, `\r` as a formula) by
  prefixing such cells with a single quote (OWASP CSV Injection).
- Display name is sanitized (control chars stripped, 30-char cap) and email
  is regex-validated before being persisted or sent to Firestore.
- The boss-damage formula has a single source of truth
  (`lib/utils/boss_damage_calculator.dart`); habit completion and the
  manual Attack button now deal the same damage.

## Local-only secrets

- `REVENUECAT_API_KEY` lives in `.env` (which is bundled into the binary as a
  Flutter asset by `flutter_dotenv`). Only the public `goog_…` / `test_…` keys
  are safe here. **Never add private server keys to `.env`.**
- The fallback in `lib/services/revenuecat_service.dart` fails fast if
  `REVENUECAT_API_KEY` is missing — there is no longer a hardcoded test key.
- `QUESTUP_STORE_PASSWORD` / `QUESTUP_KEY_PASSWORD` should be set in
  `~/.gradle/gradle.properties` (which is not committed) or as environment
  variables in CI.
