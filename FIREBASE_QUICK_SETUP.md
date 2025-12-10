# Quick Firebase Setup Guide

## Option 1: Interactive Setup (Recommended)

Run this command in your terminal:

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
flutterfire configure
```

This will:
1. Show you a list of your 11 Firebase projects
2. Let you select one or create a new one
3. Automatically generate `firebase_options.dart`
4. Download config files for Android/iOS

## Option 2: Use the Helper Script

```bash
./setup_firebase.sh
```

## Option 3: Create New Firebase Project First

1. Go to https://console.firebase.google.com
2. Click "Add project"
3. Name it "apartment-management" (or any name)
4. Then run: `flutterfire configure`

## After Configuration

Once `flutterfire configure` completes:

1. **Check if `lib/firebase_options.dart` was created**
2. **Update `lib/config/app_config.dart`** to use it:

```dart
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';  // Add this import

class AppConfig {
  static Future<void> initialize() async {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,  // Add this
    );
    
    // Initialize Supabase
    await Supabase.initialize(...);
  }
}
```

## Troubleshooting

**If `flutterfire` command not found:**
```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

**To make it permanent, add to `~/.zshrc`:**
```bash
echo 'export PATH="$PATH:$HOME/.pub-cache/bin"' >> ~/.zshrc
source ~/.zshrc
```

**If you need to login to Firebase:**
```bash
firebase login
```

## What Gets Created

After running `flutterfire configure`:
- ✅ `lib/firebase_options.dart` - Firebase configuration
- ✅ `android/app/google-services.json` - Android config
- ✅ `ios/Runner/GoogleService-Info.plist` - iOS config
- ✅ Android build files updated automatically

## Next Steps

After Firebase is configured:
1. Uncomment Firebase initialization in `app_config.dart`
2. Test the app: `flutter run`
3. Configure Firebase Storage rules (for image uploads)
4. Set up Cloud Messaging (for push notifications)

