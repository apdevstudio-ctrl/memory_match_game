# 🎮 Memory Match Game - Flutter App

A fun and engaging memory matching game for all ages with user authentication, Google Ads integration, and cloud data storage.

## 📋 Features

- ✅ **User Authentication** (Email/Password via Firebase)
- ✅ **Memory Matching Game** (Simple yet addictive gameplay)
- ✅ **Google AdMob Integration** (Banner & Interstitial Ads)
- ✅ **Cloud Storage** (High scores & user data in Firestore)
- ✅ **Delete Account** functionality
- ✅ **Score Tracking** with bonuses for time and moves
- ✅ **Beautiful UI** with gradient backgrounds and animations

## 🚀 Quick Start

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Firebase account
- Google AdMob account

### Installation Steps

1. **Clone/Create the project**
```bash
flutter create memory_match_game
cd memory_match_game
```

2. **Replace files with provided code**
    - Copy all provided files to their respective locations

3. **Install dependencies**
```bash
flutter pub get
```

4. **Setup Firebase**
    - Follow instructions in `FIREBASE_SETUP.md`
    - Download and place `google-services.json` in `android/app/`
    - Download and place `GoogleService-Info.plist` in `ios/Runner/`

5. **Setup Google AdMob**
    - Follow instructions in `ADMOB_SETUP.md`
    - Replace test ad unit IDs with your real IDs for production

6. **Run the app**
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   └── card_model.dart           # Game card model
├── screens/
│   ├── splash_screen.dart        # Splash screen
│   ├── auth/
│   │   ├── login_screen.dart     # Login screen
│   │   └── signup_screen.dart    # Sign up screen
│   ├── home/
│   │   └── home_screen.dart      # Home dashboard
│   ├── game/
│   │   └── game_screen.dart      # Memory match game
│   └── profile/
│       └── profile_screen.dart   # User profile
└── services/
    ├── auth_service.dart          # Authentication service
    └── ad_service.dart            # Ad management service
```

## 🎮 How to Play

1. **Sign Up/Login** to your account
2. **Tap "Play Game"** from the home screen
3. **Match pairs** of emoji cards by remembering their positions
4. **Complete the game** to earn points based on:
    - Base score (10 points per match)
    - Time bonus (faster = more points)
    - Move bonus (fewer moves = more points)
5. **Beat your high score!**

## 🔧 Configuration

### Firebase Configuration

Edit `lib/services/auth_service.dart` to customize:
- User data structure
- Score calculation logic
- Authentication methods

### Ad Configuration

Edit `lib/services/ad_service.dart` to:
- Change ad placement
- Adjust ad frequency
- Add rewarded ads for hints

### Game Configuration

Edit `lib/screens/game/game_screen.dart` to:
- Change number of cards (currently 12)
- Modify emoji sets
- Adjust difficulty levels
- Customize scoring system

## 🔐 Security

**Firestore Rules** (already provided in Firebase setup):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 📱 Testing

### Test with Firebase Local Emulator (Optional)
```bash
firebase emulators:start
```

### Test Ads
- App uses test ad IDs by default
- Real ads will only show after replacing with production IDs

## 🚢 Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📝 Important Notes

1. **Test Ad IDs**: The app comes with test ad IDs. Replace them before publishing!
2. **Firebase Rules**: Update Firestore rules before production
3. **App ID**: Change package name from `com.example.memory_match_game` to your own
4. **Privacy Policy**: Add privacy policy URL for AdMob compliance

## 🐛 Troubleshooting

### Common Issues

1. **Build fails**: Run `flutter clean && flutter pub get`
2. **Firebase not working**: Ensure `google-services.json` is in correct location
3. **Ads not showing**: Check AdMob account status and ad unit IDs
4. **Authentication errors**: Verify Firebase Authentication is enabled

### Dependencies Not Installing?
```bash
flutter pub cache repair
flutter pub get
```

## 📊 Analytics & Monetization

- **Firebase Analytics**: Automatically tracks user engagement
- **AdMob**: Banner ads on home screen, interstitial ads after game completion
- **In-App Purchases**: Can be added for ad removal (not included)

## 🎨 Customization Ideas

1. Add difficulty levels (Easy/Medium/Hard)
2. Include sound effects and music
3. Add daily challenges
4. Implement leaderboards
5. Add more game themes
6. Include rewarded ads for hints
7. Add social sharing features

## 📄 License

This project is provided as-is for educational purposes.

## 👥 Support

For issues or questions:
1. Check Firebase documentation
2. Review Flutter documentation
3. Check AdMob policies

---

**Happy Gaming! 🎮**