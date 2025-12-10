# Remaining Tasks

## 🔴 Critical - Must Do First

### 1. Generate Code Files (Required for app to compile)
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```
**Status**: ❌ Not done - Models won't work without this

### 2. Complete Supabase Database Setup
**Status**: ⚠️ Partially done (4/8 migrations completed)

**What's done:**
- ✅ `buildings` table created
- ✅ `users` table created  
- ✅ `visitors` table created
- ✅ `notifications` table created
- ✅ `audit_logs` table created

**What's remaining:**
- ❌ Run `supabase_setup_remaining.sql` in Supabase SQL Editor:
  - Add foreign key constraint for `buildings.admin_id`
  - Create `get_resident_id_by_apartment()` function
  - Enable Row Level Security (RLS) on all tables
  - Create RLS policies for access control

**Action**: Open Supabase Dashboard → SQL Editor → Run `supabase_setup_remaining.sql`

### 3. Firebase Setup (Required for push notifications)
**Status**: ❌ Not started

**Steps:**
1. Create Firebase project at https://console.firebase.google.com
2. Add Android app to Firebase project
3. Add iOS app to Firebase project
4. Download `google-services.json` → place in `android/app/`
5. Download `GoogleService-Info.plist` → place in `ios/Runner/`
6. Run: `flutterfire configure`
7. Configure Firebase Storage for image uploads

## 🟡 Important - For Core Functionality

### 4. Fix Service Layer Issues
**Status**: ⚠️ Needs fixes

**Issues to fix:**
- `auth_service.dart`: Update to use correct Supabase column names (snake_case)
- `visitor_service.dart`: Update to use correct Supabase column names
- `notification_service.dart`: Update to use correct Supabase column names
- Add proper error handling
- Fix date/time formatting for Supabase

### 5. Complete Admin Features
**Status**: ⚠️ Partially done

**Missing:**
- User creation dialog/form
- User editing functionality
- Password reset functionality
- Real statistics from database (currently shows 0)
- Building information management screen

### 6. Complete Guard Features
**Status**: ⚠️ Partially done

**Missing:**
- Image upload to Firebase Storage (currently just stores local path)
- Resident ID lookup from apartment number (use the function we created)
- OTP verification screen
- Frequent visitor management

### 7. Complete Resident Features
**Status**: ⚠️ Partially done

**Missing:**
- Real-time visitor updates (Supabase real-time subscriptions)
- Profile management screen
- Recent activity tracking
- Personal statistics

## 🟢 Nice to Have - Additional Features

### 8. Additional Features
- Biometric authentication (local_auth setup)
- Move-in/Move-out tracking
- Document management system
- Staff management
- Attendance tracking
- Analytics and reporting
- Secure messaging between residents and guards
- Call functionality (without revealing numbers)

## 📋 Quick Checklist

### Immediate (Before running app):
- [ ] Run `flutter pub get`
- [ ] Run `flutter pub run build_runner build --delete-conflicting-outputs`
- [ ] Run `supabase_setup_remaining.sql` in Supabase
- [ ] Fix service layer column name mappings

### Before Production:
- [ ] Set up Firebase project
- [ ] Configure Firebase Storage
- [ ] Complete admin user management
- [ ] Implement image upload
- [ ] Add real-time subscriptions
- [ ] Test all workflows
- [ ] Refine RLS policies based on auth

## 🔧 Quick Fixes Needed

### 1. Column Name Mismatches
The services use camelCase but Supabase uses snake_case. Need to update:
- `phoneNumber` → `phone_number`
- `apartmentNumber` → `apartment_number`
- `buildingId` → `building_id`
- `isPasswordChanged` → `is_password_changed`
- `lastLoginAt` → `last_login_at`
- `fcmToken` → `fcm_token`
- `profileImageUrl` → `profile_image_url`
- `createdAt` → `created_at`
- `updatedAt` → `updated_at`

### 2. Date Formatting
Supabase expects ISO 8601 strings. Current code uses `toIso8601String()` which should work, but need to verify.

### 3. JSON Serialization
Models need `.g.dart` files generated for JSON serialization to work.

## 🎯 Priority Order

1. **Generate code files** (5 min) - Required for compilation
2. **Complete Supabase setup** (10 min) - Required for database
3. **Fix service layer** (30 min) - Required for functionality
4. **Firebase setup** (30 min) - Required for notifications
5. **Complete missing features** (ongoing) - For full functionality

