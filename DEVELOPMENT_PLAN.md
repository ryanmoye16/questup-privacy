# QuestUp Development Plan v2

**Created:** 2026-07-10  
**Previous Plan:** v1 (completed Phases 1-3)  
**Current State:** 133 lib files (27,151 lines), 39 test files (6,963 lines), 513 tests, 0 errors, 0 warnings  

## What's Been Done (Plan v1)

- ✅ Phase 1: Release readiness — keystore, RevenueCat webhook, App Check, Crashlytics, git purge
- ✅ Phase 2: Test coverage — 58 new service tests (cloud_sync, premium, accountability + 97 from audit)
- ✅ Phase 3: Architecture — 3 screens split (stats 764→259, premium 650→273, add_habit 645→430), Selectors added, Semantics on nav bar

## Current Gaps

| Area | Current | Target |
|------|---------|--------|
| Line coverage | 16.6% (1,380/8,304) | 45%+ |
| Files > 500 lines | 10 | 5 or fewer |
| Untested services | 6 (celebration, notification, reminder, revenuecat, snackbar, widget) | 0 |
| Screen widget tests | 0 of 7 core screens | 4+ |
| Outdated dependencies | 14 packages with major bumps | All current |
| Firebase setup docs | Written, not deployed | Deployed |
| CI/CD | None | Full pipeline |

---

## Phase 1: Commit & Deploy Foundation (Week 1)

### 1.1 Commit All Work
All audit fixes and Phase 1-3 work is uncommitted (77 changed files, 30 untracked). Need to:
- Stage and commit all changes in logical groups
- Push to both remotes
- Verify clean working tree

### 1.2 Deploy Firebase Infrastructure
- Install functions dependencies: `cd functions && npm install`
- Set webhook secret: `firebase functions:secrets:set REVENUECAT_WEBHOOK_SECRET`
- Deploy Cloud Function: `firebase deploy --only functions`
- Deploy Firestore rules: `firebase deploy --only firestore:rules`
- Enable App Check in Firebase Console (Play Integrity + App Attest)
- Configure RevenueCat webhook URL in dashboard

### 1.3 Set Up GitHub Actions CI
- Create `.github/workflows/test.yml` — runs `flutter test` on every PR
- Create `.github/workflows/analyze.yml` — runs `flutter analyze` with zero-error gate
- Add `flutter test --coverage` with lcov reporting
- Cache Flutter SDK and pub packages for speed

---

## Phase 2: Test Coverage Push (Weeks 2-3)

**Goal:** 45%+ line coverage, 600+ tests

### 2.1 Remaining Service Tests
6 services still untested:

| Service | Lines | Priority | Est. Tests |
|---------|-------|----------|------------|
| `celebration_service.dart` | 437 | MEDIUM | 8-12 |
| `reminder_service.dart` | 191 | HIGH | 8-10 |
| `notification_service.dart` | 85 | MEDIUM | 5-8 |
| `revenuecat_service.dart` | 288 | HIGH | 8-10 |
| `snackbar_service.dart` | 142 | LOW | 5-8 |
| `widget_service.dart` | 75 | LOW | 3-5 |

### 2.2 Screen Widget Tests
Zero screen widget tests currently. The home_screen test needs investigation into singleton initialization (`PremiumService` / `SeasonService` `LateInitializationError`). Fix approach: initialize services in `setUp` before pumping.

| Screen | Priority | What to Test |
|--------|----------|-------------|
| `home_screen` | HIGH | Renders, FAB, empty state, habit cards, XP bar |
| `settings_screen` | HIGH | Toggles, version, navigation |
| `add_habit_screen` | MEDIUM | Form validation, save, schedule selector |
| `stats_screen` | MEDIUM | Charts, breakdown, achievements |

### 2.3 Fix Order-Dependent Integration Tests
- Add independent `setUp()` to each `group()` in `test/integration/complete_habit_flow_test.dart`
- Enable `--test-randomize-ordering-seed` in CI

---

## Phase 3: Dependency Modernization (Week 3)

14 packages have major version bumps. These are breaking changes — migrate one at a time with tests as safety net.

### 3.1 Firebase Packages (Highest Risk)
| Package | Current → Target | Breaking Changes |
|---------|------------------|------------------|
| `firebase_core` | 3.15 → 4.11 | Init API, App Check integration |
| `firebase_auth` | 5.7 → 6.5 | Provider changes, token handling |
| `cloud_firestore` | 5.6 → 6.6 | Query API, snapshots |
| `firebase_app_check` | 0.3 → 0.4 | Token provider changes |
| `firebase_crashlytics` | 4.3 → 5.2 | Error recording API |

**Strategy:** Update `firebase_core` first, then `firebase_auth` + `cloud_firestore` together (they share internals), then App Check + Crashlytics.

### 3.2 Other Packages
| Package | Current → Target | Breaking Changes |
|---------|------------------|------------------|
| `google_sign_in` | 6.3 → 7.2 | Platform interface |
| `flutter_local_notifications` | 18.0 → 22.0 | Android 14+ permissions |
| `home_widget` | 0.6 → 0.9 | API redesign |
| `share_plus` | 10.1 → 13.2 | Platform interface |
| `intl` | 0.19 → 0.20 | Date formatting |
| `audioplayers` | 6.6 → 6.8 | Minor |
| `purchases_flutter` | 10.0 → 10.4 | Minor |

---

## Phase 4: Split Remaining Large Files (Weeks 4-5)

10 files still over 500 lines. Priority by impact:

### 4.1 Screen Splits (extract build methods to widgets)
| File | Lines | Strategy |
|------|-------|----------|
| `quest_chain_list_screen.dart` | 619 | Extract `CreateQuestDialog` (already nested StatefulWidget), quest chain cards |
| `inventory_screen.dart` | 610 | Extract `EquipmentTab`, `ConsumablesTab`, item details |
| `pet_screen.dart` | 609 | Extract `PetCard`, `EggShop`, `FeedingPanel` |
| `pomodoro_screen.dart` | 586 | Extract `HabitLinkSection`, `PomodoroSettings` (timer already extracted) |
| `onboarding_screen.dart` | 568 | Extract each page into `widgets/onboarding/` |
| `avatar_collection_screen.dart` | 540 | Extract avatar grid cards |
| `auth_screen.dart` | 536 | Extract `SignInForm`, `SignUpForm`, `SocialButtons` |

### 4.2 Model Splits (extract classes to separate files)
| File | Lines | Strategy |
|------|-------|----------|
| `models.dart` | 697 | Split `Habit`, `UserProfile`, `Quest`, `HabitSchedule` into separate files. Keep `models.dart` as barrel re-export. |
| `inventory.dart` | 671 | Split `Item`, `ItemStats`, `UserInventory`, `ItemLibrary` into separate files. |

### 4.3 Service Split
| File | Lines | Strategy |
|------|-------|----------|
| `cloud_sync_service.dart` | 533 | Extract `AuthHandler`, `BuddyInviteHandler`, `DataSyncHandler` as separate mixins or classes |

---

## Phase 5: Feature Development (Weeks 5-8)

### 5.1 Notification Improvements
- Review `notification_service.dart` for Android 13+ runtime permission model
- Add notification channels for Android 14+
- Rich notifications with habit names and streak counts
- Notification scheduling optimization (delta-since-last-schedule)

### 5.2 Home Screen Widget
- Update Android widget to show more data (next 3 habits, not just 1)
- Add interactive "mark complete" action on widget
- Support iOS widget extension (WidgetKit)

### 5.3 Social Features
- End-to-end test of buddy invite flow with fixed Firestore rules
- Buddy habit comparison view (shared streaks, completion rates)
- Shared quest chains (multi-user accountability)

### 5.4 Premium Features
- Test premium purchase flow with deployed RevenueCat webhook
- Add premium trial period (7-day free trial)
- Advanced AI insights (pattern predictions, optimal habit times)
- Custom themes (unlock with premium)

### 5.5 Accessibility
- Add Semantics to settings tiles, stat cards, shop items, achievements
- Test with VoiceOver/TalkBack
- Ensure 48dp tap targets on all interactive elements
- Add semantic labels for all icon-only buttons

---

## Phase 6: Release Pipeline (Week 8)

### 6.1 Fastlane
- Android: `fastlane supply` for Play Store
- iOS: `fastlane deliver` for App Store
- Automated screenshot generation for store listings

### 6.2 Release Checklist
- [ ] Rotate Android keystore (generate new, update gradle config)
- [ ] Enable App Check enforcement (not just reporting) in Firebase
- [ ] Verify RevenueCat webhook fires on purchase events
- [ ] Test premium purchase → premium status → cross-device restore
- [ ] Test sign-out → wipe → re-onboarding on fresh device
- [ ] Test buddy invite flow end-to-end between two accounts
- [ ] Run full test suite on iOS simulator + Android emulator
- [ ] Verify Crashlytics receives errors in TestFlight/beta
- [ ] Update PRIVACY_POLICY.md if data collection changed
- [ ] Bump version in pubspec.yaml

---

## Priority Summary

| Phase | Timeline | Key Deliverables |
|-------|----------|-----------------|
| **Phase 1** | Week 1 | Commit all work, deploy Firebase, GitHub Actions CI |
| **Phase 2** | Weeks 2-3 | 6 service test files, 4 screen widget tests, 600+ tests, 45% coverage |
| **Phase 3** | Week 3 | Update 14 outdated dependencies (Firebase, notifications, etc.) |
| **Phase 4** | Weeks 4-5 | Split 10 remaining large files (screens, models, services) |
| **Phase 5** | Weeks 5-8 | Notifications, widgets, social, premium, accessibility |
| **Phase 6** | Week 8 | Fastlane, release checklist, keystore rotation, enforcement |

---

*Last updated: 2026-07-10. Based on post-Phase-1-3 state: 513 tests, 16.6% coverage, 10 files > 500 lines, 0 errors/warnings.*