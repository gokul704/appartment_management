# Firebase Setup Guide

## Option 1: Using FlutterFire CLI (Recommended)

1. **Install FlutterFire CLI** (if not already installed):
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **Add to PATH** (add to your `~/.zshrc` or `~/.bashrc`):
   ```bash
   export PATH="$PATH:$HOME/.pub-cache/bin"
   ```

3. **Login to Firebase**:
   ```bash
   firebase login
   ```

4. **Configure Firebase for your project**:
   ```bash
   flutterfire configure
   ```
   
   This will:
   - List your Firebase projects
   - Let you select/create a project
   - Generate `firebase_options.dart`
   - Download config files for Android/iOS

## Option 2: Manual Setup

### Step 1: Create Firebase Project
1. Go to https://console.firebase.google.com
2. Click "Add project"
3. Enter project name: "Apartment Management"
4. Enable Google Analytics (optional)
5. Create project

### Step 2: Add Android App
1. In Firebase Console, click "Add app" → Android
2. Package name: `com.example.appartment_management` (from `android/app/build.gradle.kts`)
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### Step 3: Add iOS App
1. In Firebase Console, click "Add app" → iOS
2. Bundle ID: Check `ios/Runner.xcodeproj` for bundle identifier
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`

### Step 4: Update Android Build Files

Add to `android/build.gradle.kts`:
```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

Add to `android/app/build.gradle.kts` (at the bottom):
```kotlin
plugins {
    id("com.google.gms.google-services")
}
```

### Step 5: Generate firebase_options.dart

Run:
```bash
flutterfire configure
```

Or manually create `lib/firebase_options.dart` (not recommended - use flutterfire CLI)

### Step 6: Update app_config.dart

Update `lib/config/app_config.dart`:
```dart
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';  // Add this

class AppConfig {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,  // Add this
    );
    // ... rest of code
  }
}
```

## After Setup

1. **Test Firebase connection**:
   ```bash
   flutter run
   ```

2. **Check Firebase Console**:
   - Go to Firebase Console
   - Check if your app is registered
   - Test Cloud Messaging
   - Configure Storage rules

## Firebase Storage Rules (for image uploads)

Go to Firebase Console → Storage → Rules:
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /visitors/{visitorId}/{fileName} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Firebase Cloud Messaging Setup

1. **Android**: Already configured with `google-services.json`
2. **iOS**: 
   - Enable Push Notifications in Xcode
   - Upload APNs certificate to Firebase Console

## Troubleshooting

- If `flutterfire configure` fails, make sure you're logged in: `firebase login`
- If Android build fails, check `google-services.json` is in correct location
- If iOS build fails, check `GoogleService-Info.plist` is added to Xcode project

