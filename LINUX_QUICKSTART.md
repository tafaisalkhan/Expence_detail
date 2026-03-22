# Quick Start - Running on Linux

## Prerequisites Check ✅
- Flutter is installed
- Linux desktop support is enabled
- All dependencies are ready

## Option 1: Run WITHOUT Firebase (Quick Demo)

If you want to quickly see the UI without setting up Firebase:

1. **Comment out Firebase calls temporarily**:
   - The app will show UI but authentication won't work
   
2. **Run the app**:
   ```bash
   flutter run -d linux
   ```

## Option 2: Full Setup WITH Firebase (Recommended)

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `myexpense` (or your choice)
4. Follow the wizard (Google Analytics is optional)

### Step 2: Configure Firebase Automatically

```bash
# Make sure you're in the project directory
cd /home/faisal/Documents/Projects/myexpense

# Run FlutterFire configuration
flutterfire configure
```

This will:
- List your Firebase projects
- Let you select one
- Ask which platforms to support (select Linux, Web, Android)
- Automatically generate `lib/firebase_options.dart` with correct values
- Set up all configuration files

### Step 3: Enable Firebase Services

1. **Enable Authentication**:
   - Go to Firebase Console → Authentication
   - Click "Get Started"
   - Enable "Email/Password"
   - Enable "Google" sign-in

2. **Create Firestore Database**:
   - Go to Firebase Console → Firestore Database
   - Click "Create Database"
   - Choose "Start in test mode" (for development)
   - Select your region

### Step 4: Run the App

```bash
flutter run -d linux
```

## Troubleshooting

### "No Firebase App" Error
Run: `flutterfire configure` to set up Firebase

### "Chrome is required" for Google Sign-In
Google Sign-In on Linux desktop uses web authentication, which requires Chrome/Chromium:
```bash
sudo apt install chromium-browser
```

### GL/GLES Warnings
Optional - install mesa-utils:
```bash
sudo apt install mesa-utils
```

### Port Already in Use
If you get a port error, kill the process:
```bash
fuser -k 8080/tcp
```

## Quick Commands Reference

```bash
# Run on Linux
flutter run -d linux

# Run with hot reload
flutter run -d linux --hot

# Build release version
flutter build linux --release

# Clean and rebuild
flutter clean
flutter pub get
flutter run -d linux
```

## What You'll See

1. **Login Screen**: 
   - Email/Password login
   - Google Sign-In button
   - Sign Up link

2. **Main App** (after login):
   - Expenses tab with list
   - Statistics tab with charts
   - Add expense button (+)

## Test Account

After setting up Firebase, you can:
1. Click "Sign Up"
2. Enter any email and password
3. Start adding expenses!

---

**Ready to go! 🚀**

Choose Option 1 for a quick UI demo, or Option 2 for full functionality.
