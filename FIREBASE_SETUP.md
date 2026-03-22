# Firebase Configuration Setup

To complete the Firebase setup for this app, you need to:

## 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project" and follow the setup wizard
3. Enable Google Analytics (optional)

## 2. Register Your App

### For Android:
1. In Firebase Console, click on the Android icon
2. Register app with package name: `com.example.myexpense`
3. Download `google-services.json`
4. Place it in `android/app/` directory

### For iOS:
1. In Firebase Console, click on the iOS icon
2. Register app with bundle ID: `com.example.myexpense`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

## 3. Enable Authentication Methods

1. In Firebase Console, go to Authentication
2. Click on "Sign-in method" tab
3. Enable:
   - Email/Password
   - Google Sign-in

## 4. Set up Firestore Database

1. In Firebase Console, go to Firestore Database
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose your preferred region

### Firestore Security Rules (Production):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /expenses/{expenseId} {
      allow read, write: if request.auth != null && 
                           request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
                      request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## 5. Configure Android

Add to `android/build.gradle` (project level):
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

Add to `android/app/build.gradle` (at the bottom):
```gradle
apply plugin: 'com.google.gms.google-services'
```

## 6. Configure iOS

Add Google Sign-In URL scheme to `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <!-- Replace with your REVERSED_CLIENT_ID from GoogleService-Info.plist -->
            <string>com.googleusercontent.apps.YOUR-CLIENT-ID</string>
        </array>
    </dict>
</array>
```

## 7. Run Flutter Commands

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your Flutter project (automatic setup)
flutterfire configure
```

## Quick Setup Alternative

Instead of manual setup, you can use FlutterFire CLI:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Run configuration (this will guide you through the setup)
flutterfire configure

# Select your Firebase project
# Select platforms (Android, iOS, Web)
# This will automatically generate firebase_options.dart
```

After running `flutterfire configure`, update `lib/main.dart`:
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

## Testing

After configuration:
1. Run `flutter clean`
2. Run `flutter pub get`
3. Run `flutter run`

The app should now be able to:
- Register users with email/password
- Sign in with Google
- Add, edit, and delete expenses
- View expense statistics and charts
