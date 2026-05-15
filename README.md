# QuestUp 🗡️

**A modern gamified habit tracker that turns your daily habits into epic quests.**

Build better habits, level up your life, and have fun doing it. QuestUp gamifies your productivity with XP, streaks, achievements, equipment, pets, and a character progression system that makes checking off tasks actually satisfying.

> **Note:** Cloud sync via Firebase is wired up. Set up your Firebase project and add credentials before building for release. See [Firebase Setup](#-firebase-setup) below.

## ✨ Features

### 🎮 Gamification That Actually Works
- **XP & Leveling** — Earn experience points for completing quests and level up your character
- **Streaks** — Build momentum with daily streak tracking (with real break logic)
- **Death & Penalties** — Lose 25% XP, 50% gold, streak reset, -2 levels, and wipe your boss progress when health hits zero
- **Achievements** — Unlock 15+ unique achievements like "Week Warrior" and "Quest Master"
- **Equipment Shop** — Buy gear with gold earned from completing quests
- **Avatar Evolution** — Unlock and equip different character avatars as you level up
- **Pets** — Hatch and collect pets that accompany your journey
- **Quest Chains** — Pre-built habit journeys (21-Day New Habit, Morning Routine Builder, etc.)
- **Boss Fights** — Challenge powerful bosses; every quest you complete deals damage to the active boss

### ⚔️ Equipment & Inventory
- **Gear System** — Equip weapons, armor, head gear, and shields
- **Rarity Tiers** — Common, Uncommon, Rare, Legendary, Mythic items
- **Stats** — Each item provides Strength, Intelligence, Constitution, Perception, or Speed bonuses
- **Level Requirements** — Higher-level gear requires more character levels to equip

### 🐾 Pets & Companions
- **Hatch Eggs** — Collect mysterious eggs that hatch into pets
- **Pet Levels** — Pets gain XP and level up alongside you
- **Collection** — Build a full collection of unique companions

### ☁️ Cloud Sync (Firebase)
- **Email/password & Google sign-in** — Sign up, sign in, and access your data on any device
- **Anonymous mode** — Start using the app immediately, upgrade to a permanent account later
- **Premium stored in cloud** — Purchase status syncs across devices
- **Habits & profile in Firestore** — All data backed up and synced automatically

### 💰 Premium Features
- **Deep AI Insights** — On-device streak forecasts, habit pattern analysis, early bird/night owl clustering
- **Unlimited Accountability Buddies** — Connect with more friends to stay motivated
- **Unlimited Quests** — Create as many habits as you want — no cap, no limits
- **No Ads** — The entire app is ad-free; premium is purely an upgrade for more features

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
5. Enable **Authentication** → Email/Password and Google sign-in providers
6. Enable **Firestore** → Start in test mode (lock down rules before launch)
7. Replace the placeholder config values in `android/app/google-services.json`

## 🕹️ How It Works

1. **Create a quest** — Add a habit or task you want to build
2. **Complete it** — Check off quests as you do them
3. **Earn XP & Gold** — Get experience points and gold for each completion
4. **Level up** — Accumulate XP to level up your character
5. **Build streaks** — Complete quests consistently to build streaks
6. **Watch your health** — Each missed day costs HP; at zero HP you suffer a death penalty
7. **Fight bosses** — Engage bosses from the Quest tab; every quest completion deals damage
8. **Unlock achievements** — Earn badges for milestones
9. **Buy gear** — Spend gold in the equipment shop to boost your stats
10. **Hatch pets** — Collect eggs and grow companions
11. **Evolve your avatar** — Unlock new character looks as you progress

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
├── models/
│   ├── models.dart            # Habit, UserProfile, Quest, Item, Pet
│   ├── quest_chain.dart       # Pre-built habit journeys
│   ├── achievements.dart      # Achievement definitions
│   ├── avatar.dart            # Avatar evolution system
│   ├── inventory.dart         # Equipment & items
│   ├── pets.dart              # Pet collection & hatching
│   └── rewards.dart           # Milestone rewards
├── providers/
│   ├── habit_provider.dart    # Habit state + CRUD
│   ├── user_provider.dart     # User profile + XP + inventory
│   └── quest_chain_provider.dart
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
│   ├── shop_screen.dart        # Equipment & consumables shop
│   ├── inventory_screen.dart   # View owned equipment
│   ├── pet_screen.dart         # Pet collection & eggs
│   └── settings_screen.dart
├── services/
│   ├── premium_service.dart   # Premium tier management
│   ├── cloud_sync_service.dart # Firebase Auth + Firestore
│   └── celebration_service.dart # Level-up celebrations
├── widgets/
│   ├── custom_icons.dart       # Custom painted icons
│   ├── epic_widgets.dart      # Themed UI components
│   └── epic_illustrations.dart # Custom artwork
└── theme/
    └── colors.dart            # Epic gold/purple theme colors
```

## 🤝 Contributing

Contributions welcome! Feel free to open issues and pull requests.

## 📄 License

MIT License — see LICENSE file for details.

---

**Built with ❤️ for productivity that doesn't suck.**