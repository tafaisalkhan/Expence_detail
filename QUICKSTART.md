# Quick Start Guide

## Setup in 5 Minutes

### Step 1: Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### Step 2: Configure Firebase (Automatic)
```bash
# This command will guide you through Firebase setup
flutterfire configure
```

This will:
- Prompt you to select/create a Firebase project
- Select platforms (Android, iOS, etc.)
- Automatically generate `firebase_options.dart`
- Configure your project

### Step 3: Update main.dart

Replace the Firebase initialization in `lib/main.dart`:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

### Step 4: Enable Firebase Services

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Enable **Authentication**:
   - Go to Authentication > Sign-in method
   - Enable Email/Password
   - Enable Google
4. Create **Firestore Database**:
   - Go to Firestore Database
   - Click "Create database"
   - Start in test mode (for development)

### Step 5: Run the App
```bash
flutter clean
flutter pub get
flutter run
```

## That's it! 🎉

Your expense tracking app is now ready to use!

### First Run
1. Sign up with email/password or Google
2. Add your first expense
3. View statistics in the Statistics tab

## Need Help?

- Check [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for detailed Firebase configuration
- Check [README.md](README.md) for full documentation
- For common issues, see the Troubleshooting section in README.md

## Quick Tips

### For Android Development
- Make sure you have Android SDK installed
- Use an emulator or physical device
- First build might take a few minutes

### For iOS Development (Mac only)
- Xcode must be installed
- Use iOS Simulator or physical device
- Run `pod install` in ios folder if needed

### Development Mode
The app is configured for quick testing with:
- Test mode Firestore (anyone can read/write)
- Debug mode enabled

**Remember to configure security rules before production!**
