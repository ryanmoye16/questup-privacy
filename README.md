# QuestUp 🗡️

**A modern gamified habit tracker that turns your daily habits into epic quests.**

Build better habits, level up your life, and have fun doing it. QuestUp gamifies your productivity with XP, streaks, achievements, and a character progression system that makes checking off tasks actually satisfying.

> **Note:** Cloud sync via Firebase is wired up. Set up your Firebase project and add credentials before building for release. See [Firebase Setup](#-firebase-setup) below.

## ✨ Features

### 🎮 Gamification That Actually Works
- **XP & Leveling** — Earn experience points for completing quests and level up your character
- **Streaks** — Build momentum with daily streak tracking (with real break logic)
- **Achievements** — Unlock 15 unique achievements like "Week Warrior" and "Quest Master"
- **Health & Mana** — Your character's vitals, affected by your performance
- **Quest Chains** — Pre-built habit journeys (21-Day New Habit, Morning Routine Builder, etc.)

### ☁️ Cloud Sync (Firebase)
- **Email/password accounts** — Sign up, sign in, and access your data on any device
- **Anonymous mode** — Start using the app immediately, upgrade to a permanent account later
- **Premium stored in cloud** — Purchase status syncs across devices
- **Habits & profile in Firestore** — All data backed up and synced automatically

### 💰 Premium Features
- **Deep AI Insights** — On-device streak forecasts and pattern analysis
- **Unlimited Accountability Buddies** — Connect with more friends
- **Advanced Statistics** — Detailed charts and weekly trends
- **Exclusive Themes** — Premium-only color palettes
- **Unlimited Data Export** — Export without limits

### 📱 Modern Mobile Experience
- **Native iOS/Android** — Built with Flutter for smooth, fast performance
- **Offline-first** — Works without internet, syncs when connected
- **Notifications** — Set daily reminders with time picker
- **Home screen widget** — Android widget showing next habit, streak, and completions today
- **Flutter Web** — Runs in the browser

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.5.0+
- Dart 3.5.0+
- Firebase project (free tier works fine)

### Installation

```bash
# Clone the repository
git clone https://github.com/ryanmoye16/questup.git
cd questup

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web
```

## 🔥 Firebase Setup

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add an Android app: package name `com.ryanmoye.questup`, add SHA-1 from `keytool -list -v -keystore ~/.android/debug.keystore`
3. Download `google-services.json` → place at `android/app/google-services.json`
4. Add an iOS app: bundle ID `com.ryanmoye.questup`, download `GoogleService-Info.plist` → place at `ios/Runner/GoogleService-Info.plist`
5. Enable **Authentication** → Email/Password sign-in provider
6. Enable **Firestore** → Start in test mode (lock down rules before launch)
7. Replace the placeholder config values in `android/app/google-services.json`

## 🕹️ How It Works

1. **Create a quest** — Add a habit or task you want to build
2. **Complete it** — Check off quests as you do them
3. **Earn XP** — Get experience points for each completion
4. **Level up** — Accumulate XP to level up your character
5. **Build streaks** — Complete quests consistently to build streaks
6. **Unlock achievements** — Earn badges for milestones
7. **Don't break the chain** — Missing a day breaks your streak

## 🏆 Achievement List

| Achievement | Description | XP Reward |
|------------|-------------|-----------|
| 🎯 First Steps | Complete your first quest | 25 |
| 🔥 Getting Warmed Up | Maintain a 3-day streak | 50 |
| 💪 Week Warrior | Maintain a 7-day streak | 100 |
| ⚡ Unstoppable | Maintain a 30-day streak | 500 |
| 🏆 Getting Things Done | Complete 10 quests total | 75 |
| 🚀 Productivity Machine | Complete 50 quests total | 200 |
| 👑 Quest Master | Complete 100 quests total | 500 |
| ⭐ Rising Star | Reach level 5 | 100 |
| 🌟 Adventurer | Reach level 10 | 250 |
| 🎖️ Veteran | Reach level 25 | 500 |
| 📅 Daily Devotee | Have 5 daily habits active | 75 |
| ✨ Perfect Day | Complete all daily quests in one day | 100 |
| 🌈 Comeback Kid | Return after missing a day | 50 |
| 🐦 Early Bird | Complete a quest before 9am | 50 |
| 🦉 Night Owl | Complete a quest after 9pm | 50 |

## 🛠️ Tech Stack

- **Framework:** Flutter 3.5+
- **Language:** Dart
- **State Management:** Provider
- **Backend:** Firebase (Auth + Firestore)
- **Local Storage:** SharedPreferences
- **Notifications:** flutter_local_notifications
- **AI:** On-device insights (InsightsEngine + PredictionEngine, zero cloud cost)
- **IAP:** RevenueCat (hooks ready for real payments)

## 📂 Project Structure

```
lib/
├── main.dart                  # App entry point
├── main_navigation.dart       # Bottom tab navigation
├── models/
│   ├── models.dart            # Habit, UserProfile, Quest
│   ├── quest_chain.dart       # Pre-built habit journeys
│   ├── achievements.dart      # Achievement definitions
│   └── avatar.dart            # Avatar evolution system
├── providers/
│   ├── habit_provider.dart    # Habit state + CRUD
│   ├── user_provider.dart     # User profile + XP
│   ├── quest_chain_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── home_screen.dart       # Today's quests
│   ├── insights_screen.dart   # Stats + AI insights
│   ├── profile_screen.dart    # Profile + account settings
│   ├── social_circles_screen.dart  # Accountability buddies
│   ├── add_habit_screen.dart  # Add/edit habit
│   ├── onboarding_screen.dart # 4-step onboarding
│   ├── auth_screen.dart       # Sign in / sign up
│   ├── premium_screen.dart     # Premium upgrade
│   ├── achievements_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── premium_service.dart   # Premium tier management
│   ├── cloud_sync_service.dart # Firebase Auth + Firestore
│   ├── reminder_service.dart  # Local notifications
│   ├── insights_engine.dart   # AI pattern analysis
│   ├── prediction_engine.dart # Streak forecasting
│   ├── notification_service.dart
│   └── sound_service.dart
└── theme/
    └── colors.dart
```

## 🤝 Contributing

Contributions welcome! Feel free to open issues and pull requests.

## 📄 License

MIT License — see LICENSE file for details.

---

**Built with ❤️ for productivity that doesn't suck.**
