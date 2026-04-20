# QuestUp 🗡️

**A modern gamified habit tracker that turns your daily habits into epic quests.**

Build better habits, level up your life, and have fun doing it. QuestUp gamifies your productivity with XP, streaks, achievements, and a character progression system that makes checking off tasks actually satisfying.

![QuestUp Screenshot](https://via.placeholder.com/800x400?text=QuestUp+Habit+Tracker)

## ✨ Features

### 🎮 Gamification That Actually Works
- **XP & Leveling** — Earn experience points for completing quests and level up your character
- **Streaks** — Build momentum with daily streak tracking (with real break logic)
- **Achievements** — Unlock 15 unique achievements like "Week Warrior" and "Quest Master"
- **Health & Mana** — Your character's vitals, affected by your performance

### 📱 Modern Mobile Experience
- **Native iOS/Android** — Built with Flutter for smooth, fast performance
- **Offline-first** — Works without internet, syncs locally
- **Beautiful UI** — Clean, modern design with satisfying micro-interactions
- **Notifications** — Set daily reminders so you never miss a quest

### ✅ Habit Tracking That Fits Your Life
- **Daily habits** — Things you do every day
- **Weekly habits** — Things you do on a weekly schedule
- **To-dos** — One-off tasks that need doing
- **Priority levels** — Focus on what matters most
- **Custom XP rewards** — Set how much XP each quest is worth

### 📊 Stats & Insights
- Weekly completion charts
- Habit type breakdown
- Achievement progress
- Longest streak tracking

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.5.0+
- Dart 3.5.0+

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
|-------------|-------------|-----------|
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
- **Local Storage:** SharedPreferences
- **Notifications:** flutter_local_notifications
- **Audio:** audioplayers
- **Architecture:** Clean Architecture (UI / Business Logic / Data layers)

## 📂 Project Structure

```
lib/
├── main.dart              # App entry point
├── main_navigation.dart   # Bottom tab navigation
├── models/                # Data models
│   └── models.dart        # Habit, UserProfile, Quest
├── providers/             # State management
│   ├── habit_provider.dart
│   └── user_provider.dart
├── screens/               # App screens
│   ├── home_screen.dart
│   ├── quest_screen.dart
│   ├── stats_screen.dart
│   ├── profile_screen.dart
│   ├── add_habit_screen.dart
│   ├── onboarding_screen.dart
│   └── settings_screen.dart
├── services/              # Business logic
│   ├── achievement_service.dart
│   ├── notification_service.dart
│   └── sound_service.dart
├── theme/                 # Design system
│   └── colors.dart
└── widgets/               # Reusable components
    ├── habit_card.dart
    ├── xp_bar.dart
    ├── streak_banner.dart
    └── achievement_popup.dart
```

## 🤝 Contributing

Contributions welcome! Feel free to open issues and pull requests.

## 📄 License

MIT License — see LICENSE file for details.

---

**Built with ❤️ for productivity that doesn't suck.**
