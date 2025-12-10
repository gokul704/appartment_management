# Setup Instructions

## Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Supabase account
- Firebase account (for push notifications)

## Initial Setup

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Generate Code

Run the build runner to generate JSON serialization code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Configure Supabase

1. Create a new Supabase project at https://supabase.com
2. Get your Supabase URL and anon key from the project settings
3. Update `lib/config/supabase_config.dart` with your credentials:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 4. Set up Database Schema

1. Go to your Supabase project SQL Editor
2. Run the SQL scripts from `DATABASE_SCHEMA.md` to create all tables
3. Set up Row Level Security (RLS) policies as needed

### 5. Configure Firebase

1. Create a new Firebase project at https://console.firebase.google.com
2. Add Android and iOS apps to your Firebase project
3. Download configuration files:
   - Android: `google-services.json` → place in `android/app/`
   - iOS: `GoogleService-Info.plist` → place in `ios/Runner/`
4. Follow Firebase setup instructions for Flutter:
   - https://firebase.flutter.dev/docs/overview

### 6. Android Configuration

Add to `android/app/build.gradle`:

```gradle
dependencies {
    // ... existing dependencies
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-messaging'
}
```

### 7. iOS Configuration

1. Enable push notifications in Xcode:
   - Open `ios/Runner.xcworkspace`
   - Select Runner target → Signing & Capabilities
   - Add "Push Notifications" capability

2. Update `ios/Runner/Info.plist` if needed for camera permissions:

```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to take visitor photos</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select visitor photos</string>
```

## Running the App

```bash
flutter run
```

## Project Structure

```
lib/
├── config/          # Configuration files
├── models/          # Data models
├── screens/         # UI screens
│   ├── admin/       # Admin-specific screens
│   ├── resident/    # Resident-specific screens
│   └── guard/       # Guard-specific screens
├── services/        # Business logic services
├── utils/           # Utility functions
└── widgets/         # Reusable widgets
```

## Features Implemented

✅ Phone-based authentication with SHA-256 password hashing
✅ Role-based access control (Admin, Resident, Guard)
✅ Forced password change on first login
✅ Visitor management system
✅ QR code generation and scanning
✅ OTP generation
✅ Push notifications setup
✅ Admin dashboard structure
✅ Resident dashboard with approval workflow
✅ Guard dashboard with visitor registration

## Next Steps

1. Complete Firebase Storage integration for image uploads
2. Implement real-time listeners for visitor updates
3. Add biometric authentication
4. Complete admin user management features
5. Add analytics and reporting
6. Implement move-in/move-out tracking
7. Add document management
8. Implement staff management

## Notes

- Default password for new users is the last 6 digits of their phone number
- QR codes and OTPs expire after 30 minutes
- All passwords are hashed using SHA-256 before storage
- The app uses Supabase for database and Firebase for push notifications

