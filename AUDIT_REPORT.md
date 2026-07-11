# QuestUp lib/ Audit Report

**Score:** 86/100 (maintains previous score with minor regressions and findings)
**Date:** 2026-07-10
**Scope:** `/Users/ryanmoye/projects/questup/lib/` (116 files, 26,522 total lines)

---

## 1. FILE INVENTORY & SIZE

**Total:** 116 Dart files across lib/ — 26,522 lines total.

### Files over 500 lines (13 files — ~29% of codebase)

| File | Lines | Severity |
|---|---|---|
| `models/models.dart` | 697 | LOW - model aggregation file |
| `screens/stats_screen.dart` | 686 | MEDIUM - large stateless widget |
| `models/inventory.dart` | 671 | HIGH - large model, likely does too much |
| `screens/premium_screen.dart` | 650 | MEDIUM |
| `screens/pomodoro_screen.dart` | 642 | MEDIUM |
| `screens/add_habit_screen.dart` | 637 | MEDIUM |
| `screens/quest_chain_list_screen.dart` | 619 | HIGH - is a `StatelessWidget` at 619 lines |
| `screens/inventory_screen.dart` | 610 | MEDIUM |
| `screens/pet_screen.dart` | 609 | MEDIUM |
| `screens/onboarding_screen.dart` | 568 | MEDIUM |
| `screens/avatar_collection_screen.dart` | 540 | MEDIUM |
| `screens/auth_screen.dart` | 536 | MEDIUM |
| `services/cloud_sync_service.dart` | 522 | MEDIUM |

> **Note:** `quest_chain_list_screen.dart` is a `StatelessWidget` at 619 lines suggesting it should be split into sub-widgets.

---

## 2. TODO / FIXME / HACK COMMENTS

**Finding: NONE FOUND** ✅

Zero TODO, FIXME, HACK, or XXX comments in the entire lib/ tree. This is excellent discipline.

---

## 3. HARDCODED STRINGS

### HIGH — Hardcoded UI strings that should be constants

| Location | String | Issue |
|---|---|---|
| `screens/auth_screen.dart:116` | `'Create your account'` / `'Sign in to your account'` | Inline title strings |
| `screens/auth_screen.dart:126-127` | `'Save your progress...'` / `'Welcome back...'` | Inline descriptions |
| `screens/auth_screen.dart:166-167` | `'Your Name'` / `'How should we call you?'` | Field labels/hints |
| `screens/auth_screen.dart:175-176` | `'Email'` / `'you@example.com'` | |
| `screens/auth_screen.dart:184-185` | `'Password'` / `'At least 6 characters'` / `'Your password'` | |
| `screens/auth_screen.dart:194-195` | `'Confirm Password'` / `'Type your password again'` | |
| `screens/auth_screen.dart:324` | `'or'` | Divider label |
| `screens/auth_screen.dart:301-302` | `'Already have an account? Sign in'` / `"Don't have an account? Sign up"` | Toggle mode text |
| `screens/auth_screen.dart:457` | `'Continue without account'` | Skip button |
| `screens/onboarding_screen.dart:351` | `'Your name'` | Hint text |
| `screens/onboarding_screen.dart:423-426` | `'Build daily streaks'`, `'Unlock achievements'`, `'Boost your health'`, `'Track accountability'` | Feature list items |
| `models/models.dart:155` | `'Every day'` | Schedule label |
| `models/models.dart:160` | `'Some days'` | Schedule label fallback |
| `widgets/profile/account_section.dart:141` | `'No account'` | Status label |
| `widgets/profile/link_account_dialog.dart:171-172` | `'Your Name'` / `'Display name'` | Field labels |
| `services/revenuecat_service.dart:101,109` | `'Purchase successful'` / `'Purchase cancelled'` | Status messages |
| `services/cloud_sync_service.dart:115,288` | `'Success'` / `'Link failed'` | Auth result messages |
| `services/notification_service.dart:72-73` | `'Instant Notifications'` / `'Instant notifications'` | Channel name/description |
| `providers/user_provider.dart:285` | `'Unknown error'` | Error fallback |
| `screens/insights_screen.dart:62` | `'Refresh insights'` | Tooltip |
| `services/cloud_sync_service.dart:210,244,315` | `'Adventurer'` | Default display name (duplicated 4+ times) |

**Recommendation:** Centralize all user-facing strings in a dedicated `strings.dart` or i18n file.

---

## 4. `print()` vs `debugPrint()` USAGE

**Finding: ZERO `print()` calls** ✅

All debug output uses `debugPrint()` consistently. No instances of raw `print()` in the codebase.

---

## 5. DISPOSE() ANALYSIS

### Controllers properly disposed ✅

| File | Controllers | Disposed? |
|---|---|---|
| `screens/auth_screen.dart` | 4x TextEditingController | ✅ Yes (lines 54-58) |
| `screens/add_habit_screen.dart` | 2x TextEditingController | ✅ Yes (lines 63-65) |
| `screens/onboarding_screen.dart` | PageController, AnimationController, TextEditingController | ✅ Yes (lines 42-45) |
| `screens/achievements_screen.dart` | TabController (length: 4) | ✅ Yes (lines 356-358) |
| `screens/shop_screen.dart` | TabController (length: 2) | ✅ Yes (lines 26-27) |
| `screens/pomodoro_screen.dart` | PomodoroSession (wraps Timer/Stopwatch) | ✅ Yes (lines 51-53) |
| `screens/settings_screen.dart` | TextEditingController | ✅ Yes (lines 422-423) |
| `screens/social_circles_screen.dart` | TextEditingController | ✅ Yes (lines 127-128) |
| `screens/quest_chain_list_screen.dart` | _CreateQuestDialog's controllers | ✅ Yes (lines 568-570) |
| `widgets/profile/link_account_dialog.dart` | 3x TextEditingController | ✅ Yes (lines 44-48) |
| `services/celebration_service.dart` | 3x AnimationController | ✅ Yes (3 classes) |
| `services/sound_service.dart` | AudioPlayer | ✅ Yes (line 93) |
| `services/cloud_sync_service.dart` | StreamSubscription | ✅ Yes (line 62) |
| `services/premium_service.dart` | RevenueCat listener | ✅ Yes (lines 133-135) |
| `services/accountability_service.dart` | PremiumService listener | ✅ Yes (lines 33-35) |
| `main.dart` | WidgetsBindingObserver, CloudSyncService, WidgetService | ✅ Yes (lines 155-159, 170-171) |
| `screens/profile_screen.dart` | TextEditingController (inline) | ✅ Yes (line 119, disposed via `.then()`) |

### MEDIUM — Profile screen controller disposal pattern

`screens/profile_screen.dart:86` creates a `TextEditingController` inline and disposes it asynchronously:
```dart
final controller = TextEditingController(text: user.displayName);
// ...
).then((_) => controller.dispose());
```
If the dialog throws or the `.then()` callback is never reached, the controller leaks. Prefer using a StatefulWidget to ensure synchronous disposal.

---

## 6. PROVIDER `notifyListeners()` CHECK

| Provider | Calls notifyListeners()? | Notes |
|---|---|---|
| `UserProvider` | ✅ Yes | Every state mutation method calls `notifyListeners()` after `_saveUser()` |
| `HabitProvider` | ✅ Yes | Every mutation method calls `notifyListeners()` |
| `ThemeProvider` | ✅ Yes | `init()`, `toggleTheme()`, `selectTheme()` all call it |
| `QuestChainProvider` | ✅ Yes | Every method calls it |
| `SeasonService` | ✅ Yes | Uses ChangeNotifier, calls `notifyListeners()` properly |
| `AccountabilityService` | ✅ Yes | Uses ChangeNotifier, calls properly |
| `PremiumService` | ✅ Yes | Uses ChangeNotifier |

### MEDIUM — Potential stale UI in `toggleEquipItem`

`UserProvider.toggleEquipItem()` (line 307-312):
```dart
_user = updated;
await _saveUser();
await recalculateMaxHealth();
```
Where `recalculateMaxHealth()` (line 319-325) only calls `notifyListeners()` **if** `_inventory.recalculateMaxHealth()` returns non-null. If recalculating max health is a no-op (no constitution bonus equipment), `notifyListeners()` is never called and the UI is stale until the next interaction triggers a rebuild.

**Fix:** Add `notifyListeners()` directly in `toggleEquipItem()` before calling `recalculateMaxHealth()`.

---

## 7. ASYNC GAPS — MOUNTED CHECKS

### Overall: Good pattern usage ✅

88 references to `.mounted` across the codebase. Most async methods check `mounted` after `await` calls before accessing context.

### HIGH — Missing mounted checks after await in `_completeHabit`

`screens/home_screen.dart:251-310`:
```dart
SoundService().playComplete();  // line 261 — fires async but doesn't await
if (!context.mounted) return;   // ✅ line 262 — checks after await
```
However, after lines 264-309, there are **multiple** sequential `context` accesses (SnackBars, Navigator, CelebrationService) without further mounted checks between them. If the user navigates away mid-celebration, this could access a disposed context.

### LOW — `SoundService().playComplete()` fire-and-forget

The `SoundService().playComplete()` call on line 261 is fire-and-forget (no await, no error handling). If it throws, the exception is an unhandled future.

### MEDIUM — Missing mounted check in `_handleSignOut`

`screens/profile_screen.dart:77-79`:
```dart
Future<void> _handleSignOut(BuildContext context) async {
    await CloudSyncService.signOut();
    if (!context.mounted) return;  // ✅ Good
    Navigator.of(context).pushReplacement(...);
```
But `CloudSyncService.signOut()` does multiple async operations internally. Between sign-out completion and `pushReplacement`, more unmounted risk exists.

---

## 8. NULL SAFETY ISSUES — FORCED `!` OPERATORS

### HIGH — `cloud_sync_service.dart` pervasive force-unwrapping

The following patterns appear repeatedly in `cloud_sync_service.dart`:

```dart
// Line 366
return UserProfile.fromJson(doc!.data()!);  // doc assumed non-null despite ?.get()

// Lines 115, 142, 208-225, 243-244, 278
result!.user!  // chained force-unwraps

// Lines 318, 339
_firestore!.collection('users').doc(user.uid).set(...)  // _firestore checked null at method start
```

While `doc?.data() != null` guard on line 365 makes `doc!.data()!` safe here, the pattern is fragile — any refactoring that removes the null check would cause a runtime crash.

### MEDIUM — `user_provider.dart` claim.reward force-unwrap

```dart
// Line 442
await addXp(claim.reward!.xpAmount);
```
`claim.reward` is only guaranteed non-null when `claim.claimed` is true (line 440), but the null-forgiving `!` is used without a local variable. If a future refactor changes `claim.claimed` to return true when `reward` is null, this crashes.

### MEDIUM — `add_habit_screen.dart` `widget.habit!` and `widget.template!`

```dart
// Line 52
_safeHabitType(widget.template!.typeIndex)

// Lines 534, 624
final updated = widget.habit!.copyWith(...)
await context.read<HabitProvider>().deleteHabit(widget.habit!.id);
```
These are guarded by `widget.habit != null` or `widget.template != null` at the caller, but the force-unwrap pattern is spread across the file. If code is restructured without the guards, it crashes.

### MEDIUM — `missed_habits_counter.dart` `habit.lastCompleted!`

```dart
// Lines 46-48
habit.lastCompleted!.year,
habit.lastCompleted!.month,
habit.lastCompleted!.day,
```
`lastCompleted` is a `DateTime?`. While the method checks `habit.lastCompleted != null` before calling, repeated `!` unwrapping is fragile.

### LOW — `home_screen.dart` `result.bossCounterAttack!`

```dart
// Lines 81-82
result.bossCounterAttack!.bossName,
result.bossCounterAttack!.healthLost,
```
Guarded by `result.bossCounterAttack != null` check on the caller, but the same pattern.

### LOW — `season_service.dart` `_currentSeason!`

```dart
bool get hasActiveSeason => _currentSeason != null && !_currentSeason!.isExpired;
```
Safe due to the explicit null check, but redundant. Use `_currentSeason?.isExpired == false` instead.

---

## 9. ERROR HANDLING PATTERNS

### Strengths ✅
- **main.dart** wraps every service init in individual try/catch with `debugPrint` logging — graceful degradation on all platforms
- **RevenueCatService** handles purchase cancellation gracefully via string matching
- **CloudSyncService** consistently catches both `FirebaseAuthException` (typed) and generic `Exception` (fallback)
- **AccountabilityService** has try/catch on all Firebase operations
- **SoundService** wraps audio playback in try/catch
- **Season banner** color parsing uses try/catch with a sensible fallback color
- **SnackbarService** handles all error-to-UI translation centrally

### MEDIUM — Catch blocks swallow errors with generic messages

`cloud_sync_service.dart` repeatedly uses catch blocks that only log via `debugPrint` and return generic error messages:

```dart
} catch (e) {
  debugPrint('Failed to save user profile: $e');
}
```

The user never sees these errors, which is acceptable for Firestore sync failures (degraded mode), but the pattern is so pervasive that real issues could go undetected in production.

### LOW — No crash reporting / error tracking integration

No `FirebaseCrashlytics`, `Sentry`, or any error reporting framework is connected. All errors are swallowed silently or logged via `debugPrint` which is stripped in release builds on some platforms.

### LOW — Unhandled void async in `UserProvider.toggleEquipItem`

```dart
await recalculateMaxHealth();  // returns Future<void> — no try/catch
```
If `recalculateMaxHealth()` throws, the error propagates uncaught. Other methods in `UserProvider` follow the same pattern (no try/catch around service calls).

---

## 10. ADDITIONAL FINDINGS

### LOW — `models/inventory.dart` at 671 lines

This model file is very large for a pure data model + service class. Consider splitting inventory logic from data classes.

### LOW — `quest_chain_list_screen.dart` is a `StatelessWidget` embedding a `_CreateQuestDialog` StatefulWidget (619 lines total)

The screen itself is stateless, but the complexity is pushed into a private dialog widget. Consider extracting to its own file.

### LOW — Duplicate string `'Adventurer'` appears 4+ times

Used as default display name in:
- `cloud_sync_service.dart` lines 210, 244, 315
- `_createUserDocument` default parameter

Extract to a named constant in `constants/`.

### MEDIUM — SoundService singleton state management

`SoundService()` is a global singleton (factory constructor). It's initialized in `main()` with fire-and-forget, but used via `SoundService()` getter throughout the app. The `dispose()` in `main.dart` only runs on app detach. Consider lifecycle management — if `_player` is disposed but `SoundService()` is still invoked, `play()` returns early due to `null` check but this is silently ignored.

---

## FINDINGS SUMMARY BY SEVERITY

### HIGH (1)
| # | File | Finding |
|---|---|---|
| 1 | `services/cloud_sync_service.dart` | Pervasive force-unwrap (`!`) on nullable Firebase return values — fragile |

### MEDIUM (8)
| # | File | Finding |
|---|---|---|
| 1 | `providers/user_provider.dart` | `toggleEquipItem` → `recalculateMaxHealth` may skip `notifyListeners()` |
| 2 | `screens/profile_screen.dart` | Inline `TextEditingController` disposed via `.then()` — potential leak |
| 3 | `screens/add_habit_screen.dart` | Repeated `widget.habit!` / `widget.template!` force-unwraps |
| 4 | `services/habits/missed_habits_counter.dart` | Repeated `habit.lastCompleted!` across 3 lines |
| 5 | `services/cloud_sync_service.dart` | All caught errors downgraded to `debugPrint` — no user feedback |
| 6 | `screens/quest_chain_list_screen.dart` | 619-line `StatelessWidget` — violates SRP |
| 7 | `models/inventory.dart` | 671-line model/service hybrid file |
| 8 | — | No error tracking/crash reporting integration |

### LOW (10)
| # | File | Finding |
|---|---|---|
| 1 | Multiple screens | User-facing strings inline instead of constants file |
| 2 | `services/cloud_sync_service.dart` | `'Adventurer'` default name duplicated 4+ times |
| 3 | `screens/home_screen.dart` | Fire-and-forget `SoundService().playComplete()` — unhandled future |
| 4 | `screens/home_screen.dart` | Celebration sequence accesses `context` without repeated mounted checks |
| 5 | `services/season_service.dart` | `_currentSeason!` redundant force-unwrap |
| 6 | `screens/home_screen.dart` | `result.bossCounterAttack!` — guarded but fragile |
| 7 | `providers/user_provider.dart` | `claim.reward!` — guarded but fragile |
| 8 | `providers/user_provider.dart` | `toggleEquipItem` has no try/catch around `recalculateMaxHealth()` |
| 9 | `services/sound_service.dart` | Singleton lifecycle — disposed globally but silently fails after |
| 10 | — | No `.catchError()` or `.whenComplete()` patterns used on any Future |

---

**Overall assessment:** The codebase is well-structured with consistent patterns for provider state management, dispose cleanup, and error handling at the initialization layer. Main concerns are the pervasive force-unwrap pattern in `cloud_sync_service.dart` and a few potential stale-UI paths in `UserProvider`. No critical (crash-on-startup) issues found.
