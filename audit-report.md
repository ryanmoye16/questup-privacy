# QuestUp Flutter App Audit Report

**Date:** 2026-05-21  
**Auditor:** Flutter Developer Agent  
**App:** QuestUp - Modern Gamified Habit Tracker  
**Version:** 1.0.0+1  
**Total Files:** ~75 Dart files | ~26,758 lines of code

---

## Executive Summary

### Overall Health Score: **72/100**

The QuestUp app demonstrates solid foundational architecture with good state management patterns and comprehensive feature coverage. However, it has significant gaps in testing, some performance concerns, and security considerations that need attention before production deployment.

### Category Breakdown

| Category | Score | Status |
|----------|-------|--------|
| Code Quality & Architecture | 78/100 | Good |
| Performance | 65/100 | Needs Work |
| Security | 70/100 | Moderate |
| UI/UX | 75/100 | Good |
| Testing Coverage | 40/100 | Critical Gap |
| Dependencies & Maintenance | 75/100 | Good |

### Key Strengths

- **Clean Architecture**: Well-organized folder structure with clear separation of concerns
- **Provider State Management**: Proper use of ChangeNotifierProvider with good encapsulation
- **Theme System**: Comprehensive theming with light/dark mode support
- **Feature Completeness**: Rich gamification with habits, pets, achievements, boss battles, seasons
- **Data Persistence**: Good local + cloud sync strategy with Firestore backup
- **Input Validation**: Proper bounds checking in enum parsing (HabitType, HabitScheduleType)

### Critical Issues Summary

1. **CRITICAL**: Only 2 test files covering basic model serialization - no widget tests, no provider integration tests
2. **HIGH**: Memory leak risk from StreamSubscription not properly cancelled in auth listeners
3. **HIGH**: Firebase security rules not reviewed/implemented
4. **HIGH**: context.watch() in StatelessWidget (HabitCard) triggers rebuild on every habit change
5. **MEDIUM**: Multiple large files (>600 lines) that should be refactored
6. **MEDIUM**: Anonymous Firebase auth with real-time listeners creates potential security concern

---

## 1. Code Quality & Architecture

### 1.1 Project Structure & Organization

| Aspect | Assessment |
|--------|------------|
| Folder Structure | Good - Clear separation: `models/`, `providers/`, `services/`, `screens/`, `widgets/` |
| File Naming | Consistent with Flutter conventions |
| Imports | Barrel exports via `models.dart` - good pattern |
| Constants | Centralized in theme/colors.dart |

**Files exceeding 500 lines:**
- `profile_screen.dart` - 1,419 lines ⚠️
- `home_screen.dart` - 1,069 lines ⚠️
- `shop_screen.dart` - 772 lines ⚠️
- `custom_icons.dart` - 767 lines ⚠️
- `insights_screen.dart` - 764 lines ⚠️
- `user_provider.dart` - 745 lines ⚠️
- `models/models.dart` - 685 lines ⚠️
- `stats_screen.dart` - 679 lines ⚠️
- `inventory.dart` - 679 lines ⚠️

**Recommendation:** Files over 500 lines should be refactored into smaller, focused modules. Consider extracting:
- Profile screen → profile header widget, level card widget, stats grid widget
- Home screen → header widget, habit list widget, boss health bar widget

### 1.2 State Management

**Pattern Used:** Provider with ChangeNotifier

**Strengths:**
- Proper use of `ChangeNotifierProvider.value` for existing instances
- Good encapsulation - providers manage their own data
- Async initialization handled with proper loading states
- Good use of `notifyListeners()` after state changes

**Issues Found:**

| Location | Issue | Severity |
|----------|-------|----------|
| `habit_provider.dart:22-28` | Race condition in `waitForLoad()` - _loadCompleter can be null after assignment | Medium |
| `user_provider.dart` | All methods are async but many don't need to be (saveUser called in _loadUser which already has await) | Low |
| `premium_service.dart:16-18` | Singleton pattern with static factory - good | - |

### 1.3 Error Handling

| Pattern | Finding |
|---------|---------|
| try/catch blocks | Present in all async operations - good |
| debugPrint for errors | Used appropriately (not shown to users) |
| Graceful degradation | Cloud sync failures fall back to local data - good |
| Null safety | Properly handled with `?` operators |

**Issue:** No global error boundary/widget for uncaught exceptions in the UI layer.

### 1.4 Architecture Patterns

**Clean Architecture Assessment:**
- ✅ Models are pure data classes with JSON serialization
- ✅ Providers contain business logic
- ✅ Services handle external integrations (Firebase, notifications)
- ⚠️ No repository layer - direct access to SharedPreferences/Firestore in providers
- ⚠️ No dependency injection framework - hard dependencies on services

**Recommendation:** Consider introducing a repository abstraction layer for data access to improve testability and allow for easier swapping of backend implementations.

---

## 2. Performance Analysis

### 2.1 Widget Rebuild Issues

| Location | Issue | Severity |
|----------|-------|----------|
| `habit_card.dart:22-23` | **context.watch() in StatelessWidget** - Every habit completion triggers rebuild of all HabitCards | HIGH |
| `calendar_screen.dart:173,240` | context.watch() in _buildDayCell - Calendar grid rebuilds on any habit change | HIGH |
| `home_screen.dart:281` | context.watch() for UserProfile - Reasonable for header | LOW |

**Root Cause:** `HabitCard` is a `StatelessWidget` but uses `context.watch()`, causing the entire list to rebuild when any habit changes.

**Fix:** Either:
1. Convert `HabitCard` to `StatefulWidget` with local state for completion status
2. Pass `isCompletedToday` as a parameter to avoid subscribing to whole provider
3. Use `context.select()` to watch only the specific habit's completion status

### 2.2 List Rendering

**Home Screen Habit List:**
- Uses `SliverList` with `SliverChildBuilderDelegate` - good for performance
- However, rebuilds all items due to context.watch issue above
- No pagination implemented - acceptable for typical habit counts (<100)

### 2.3 Memory Leak Potential

| Location | Issue | Severity |
|----------|-------|----------|
| `cloud_sync_service.dart:39` | `_auth?.authStateChanges().listen()` - StreamSubscription not stored or cancelled | HIGH |
| `cloud_sync_service.dart:119` | `Purchases.addCustomerInfoUpdateListener()` - listener added but no explicit removal | HIGH |

**Fix:** Store StreamSubscription references and cancel them in dispose() or use a cancellation token pattern.

### 2.4 Notification Scheduling

| Location | Issue | Severity |
|----------|-------|----------|
| `habit_provider.dart:161-189` | `_scheduleHabitReminder` creates new TZDateTime each call | LOW |
| `habit_provider.dart:156` | `rescheduleAllReminders` called on every app startup | LOW |

**Performance Note:** The `rescheduleAllReminders` iteration is O(n) where n = habit count. For users with many habits, this could be optimized by checking last scheduled time.

---

## 3. Security Review

### 3.1 Authentication/Authorization

| Aspect | Status |
|--------|--------|
| Firebase Auth | Implemented via `cloud_sync_service.dart` |
| Anonymous Auth | Enabled by default (line 35-36) |
| Google Sign-In | Properly implemented with ID token validation |
| Email/Password | Basic validation (6+ chars) |
| Account Linking | Properly handles linking anonymous to permanent accounts |

**Security Note:** Anonymous Firebase auth is enabled by default, meaning a user ID is created even without explicit sign-up. This is acceptable for the app's use case but should be documented.

### 3.2 Data Storage Security

| Storage | Location | Security Assessment |
|---------|----------|---------------------|
| SharedPreferences | `habit_provider.dart:57`, `user_provider.dart:26` | Stores habits/user profile as JSON - not encrypted |
| Firestore | `cloud_sync_service.dart` | **Security rules not reviewed** ⚠️ |

**Risk:** User data (health, XP, gold, habits) is stored in plaintext SharedPreferences accessible to anyone with device access.

**Recommendation:** For production, consider:
1. Implementing Firestore security rules
2. Adding encryption for local storage (though this adds complexity)
3. Documenting that device-level encryption is handled by OS

### 3.3 API Call Security

| Service | Assessment |
|---------|------------|
| Firebase Auth | ✅ Proper credential handling |
| Firestore | ⚠️ No security rules visible in codebase |
| RevenueCat | ✅ SDK handles purchase verification server-side |

### 3.4 Firebase Security Rules (NOT REVIEWED)

**CRITICAL ACTION REQUIRED:** The codebase does not contain Firebase security rules. These must be implemented to prevent unauthorized access to user data.

**Required Rules:**
- Users can only read/write their own data
- Habits can only be accessed by owner
- User profiles have proper field restrictions
- Premium status should be verified server-side, not trusted from client

### 3.5 Input Validation

| Input | Validation | Location |
|-------|------------|----------|
| Habit name | Required (non-empty) | `add_habit_screen.dart:136-141` |
| Email | Basic format | `auth_screen.dart:470-472` |
| Password | Min 6 characters | `auth_screen.dart:483-486` |
| Display name | Non-empty | `auth_screen.dart:479-481` |

**Good:** Input validation is present in forms using `TextFormField` with validators.

---

## 4. UI/UX Review

### 4.1 Design System

| Aspect | Status |
|--------|--------|
| Theme | Full Material Design 3 with custom colors |
| Color palette | Comprehensive in `colors.dart` (168 lines) |
| Typography | Uses default Material text styles |
| Spacing | Consistent use of SizedBox and Padding |
| Dark mode | Full support via `ThemeProvider` |

**Design Consistency:** The app uses a cohesive "Epic Adventure" theme with gold, purple, and emerald colors. No explicit spacing constants - consider adding `app_spacing.dart` for consistency.

### 4.2 Accessibility

| Aspect | Status |
|--------|--------|
| Semantic widgets | Limited - mainly basic Containers |
| Screen reader | Not explicitly tested |
| Color contrast | Good - primary colors have proper contrast ratios |
| Touch targets | Standard Material sizes |
| Text scaling | Default Flutter behavior |

**Gaps:**
- No `Semantics` widgets for custom icons or interactive elements
- No explicit `excludeFromSemantics` for decorative elements
- Achievement icons use emoji (not screen-reader friendly)

### 4.3 Responsive Design

| Aspect | Assessment |
|--------|------------|
| Orientation | Not explicitly locked but uses safe areas |
| Screen sizes | Uses flexible layouts with `Expanded` widgets |
| Bottom nav | 6 tabs - works on phones, may crowd on small tablets |
| FAB positioning | Fixed to bottom-right - works well |

### 4.4 Navigation Patterns

| Pattern | Implementation |
|---------|---------------|
| Tab navigation | `IndexedStack` in `MainNavigation` - keeps state |
| Push navigation | `MaterialPageRoute` throughout |
| Modal dialogs | `showDialog()` and `showModalBottomSheet()` |
| Back navigation | Default Material behavior |

**Issue:** No `Navigator` named routes - harder to maintain. Consider using `go_router` for declarative navigation.

### 4.5 Loading & Error States

| State | Implementation |
|-------|----------------|
| Initial load | Handled by `waitForLoad()` in providers |
| Saving | No explicit loading indicators on individual saves |
| Error messages | SnackBars for transient errors |
| Empty states | `_buildEmptyState()` methods in screens |
| Network errors | Cloud failures gracefully fall back to local |

**Gap:** No global loading overlay or skeleton screens. For operations that take time, a loading indicator would improve UX.

---

## 5. Testing Coverage

### 5.1 Current Test Coverage

| Test Type | Files | Coverage |
|-----------|-------|----------|
| Unit Tests | 2 | Models, providers (basic) |
| Widget Tests | 0 | **NONE** |
| Integration Tests | 0 | **NONE** |

### 5.2 Detailed Test Assessment

**Files tested:**
- `widget_test.dart` (155 lines): Models serialization, color constants
- `onboarding_test.dart` (215 lines): ThemeProvider, UserProvider, HabitProvider initialization

**What's tested:**
- ✅ Habit model defaults and serialization
- ✅ UserProfile model copyWith and JSON roundtrip
- ✅ ThemeProvider initialization and toggle
- ✅ Onboarding flow

**What's NOT tested (critical gaps):**
- ❌ `HabitProvider.completeHabit()` logic
- ❌ Streak calculation and resetting
- ❌ XP/leveling up logic in `UserProvider.addXp()`
- ❌ Health damage and death handling
- ❌ Habit scheduling logic (`shouldDoToday`, `isOnTrack`)
- ❌ Cloud sync merge logic
- ❌ Premium feature gating
- ❌ Any widget tests for UI components
- ❌ Any integration tests for user flows

### 5.3 Test Quality

| Metric | Assessment |
|--------|------------|
| Test isolation | Good - uses `SharedPreferences.setMockInitialValues()` |
| Async handling | Proper use of `Future.delayed(Duration.zero)` |
| Assertions | Basic - checks values exist, not behavior |
| Edge cases | Not covered |

**Recommendation:** Test coverage should be at minimum 70% for production. Priority tests to add:
1. `HabitProvider` business logic (streaks, completions)
2. `UserProvider` XP/leveling/health damage
3. Widget tests for `HabitCard`, `HomeScreen`
4. Integration test for complete habit flow

---

## 6. Dependencies & Maintenance

### 6.1 Package Versions

| Package | Version | Status |
|---------|---------|--------|
| flutter | SDK ^3.5.0 | ✅ Current |
| provider | ^6.1.2 | ✅ Up to date (latest 6.1.2) |
| shared_preferences | ^2.3.3 | ✅ Current |
| firebase_core | ^3.6.0 | ⚠️ Check for updates |
| firebase_auth | ^5.3.0 | ⚠️ Check for updates |
| cloud_firestore | ^5.4.0 | ⚠️ Check for updates |
| google_sign_in | ^6.2.0 | ✅ Current |
| purchases_flutter | ^10.0.1 | ⚠️ Check for updates |
| flutter_local_notifications | ^18.0.1 | ⚠️ Check for updates |
| audioplayers | ^6.1.0 | ⚠️ Check for updates |

### 6.2 Known Compatibility

| Issue | Location | Recommendation |
|-------|----------|----------------|
| `universal_html` for web detection | `pubspec.yaml:29` | Consider using `kIsWeb` constant instead |
| Firebase iOS minimum | Check iOS Podfile | Ensure iOS 12+ for latest Firebase SDKs |

### 6.3 Deprecated/Unmaintained

- No deprecated packages detected
- `home_widget` for Android widget - not reviewed

### 6.4 Security Vulnerabilities

| Package | Potential Issue | Status |
|---------|----------------|--------|
| `audioplayers` | Audio file loading from network | Low risk |
| `flutter_svg` | SVG parsing | Update regularly |
| Firebase packages | Server-side validation | Requires Firestore rules |

---

## Findings Summary by Severity

### CRITICAL

| ID | Category | Finding | Location |
|----|----------|---------|----------|
| C1 | Testing | No widget tests or integration tests | `test/` folder |
| C2 | Security | Firebase security rules not implemented | Firestore database |
| C3 | Testing | Core business logic (streaks, XP, damage) untested | `habit_provider.dart`, `user_provider.dart` |

### HIGH

| ID | Category | Finding | Location |
|----|----------|---------|----------|
| H1 | Performance | Memory leak - StreamSubscription not cancelled | `cloud_sync_service.dart:39` |
| H2 | Performance | Memory leak - Purchases listener not removed | `premium_service.dart:119` |
| H3 | Performance | context.watch in StatelessWidget (HabitCard) | `habit_card.dart:22-23` |
| H4 | Performance | context.watch in calendar grid | `calendar_screen.dart:173` |

### MEDIUM

| ID | Category | Finding | Location |
|----|----------|---------|----------|
| M1 | Architecture | 9 files exceeding 500 lines | Multiple locations |
| M2 | UI/UX | No Semantic widgets for accessibility | Throughout |
| M3 | Architecture | No repository abstraction layer | Data access |
| M4 | Security | Anonymous auth by default | `cloud_sync_service.dart:35-36` |
| M5 | UI/UX | No loading overlays for async operations | Throughout |

### LOW

| ID | Category | Finding | Location |
|----|----------|---------|----------|
| L1 | Performance | Race condition in waitForLoad | `habit_provider.dart:22-28` |
| L2 | Architecture | No named routes for navigation | `main_navigation.dart` |
| L3 | Code | Duplicate GoogleSignIn instances | `auth_screen.dart`, `profile_screen.dart` |
| L4 | UI/UX | Achievement badges use emoji (not accessible) | `achievements.dart` |

---

## Recommendations (Priority Order)

### Immediate (Before Release)

1. **Add Firebase security rules** - Required for production
2. **Add widget tests for HabitCard** - Critical UI component
3. **Fix context.watch in StatelessWidget** - Performance issue affects all users
4. **Cancel StreamSubscription on dispose** - Memory leak

### Short-term (Next Sprint)

5. **Add provider integration tests** - Streak logic, XP calculation
6. **Refactor large files** - ProfileScreen (1,419 lines) is priority
7. **Add loading state widgets** - Global loading overlay
8. **Fix memory leaks in services** - Proper cleanup

### Medium-term

9. **Implement repository pattern** - Improve testability
10. **Add accessibility widgets** - Semantics for custom components
11. **Set up CI/CD with test coverage gate** - Enforce 70%+ coverage
12. **Move to named navigation** - Consider go_router

---

## Appendix: File Statistics

| Metric | Value |
|--------|-------|
| Total Dart files | ~75 |
| Total lines of code | ~26,758 |
| Largest file | `profile_screen.dart` (1,419 lines) |
| Average file size | ~357 lines |
| Providers | 4 |
| Screens | 20+ |
| Widgets | 10+ |
| Services | 12+ |

---

*Report generated by Flutter Developer Agent*  
*Last updated: 2026-05-21*