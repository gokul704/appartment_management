# Pending Tasks Summary

## ✅ Completed
- [x] Supabase database setup (all tables, RLS policies, functions)
- [x] Code generation (.g.dart files)
- [x] Model JSON serialization (camelCase ↔ snake_case mapping)
- [x] DateTime converters
- [x] All core services implemented

## 🔴 Critical - Must Fix Before Running App

### 1. Firebase Configuration ⚠️
**Status**: Not configured - App will crash on startup

**Issue**: `firebase_options.dart` doesn't exist, but `app_config.dart` tries to initialize Firebase.

**Quick Fix Option 1** (Temporary - to test without Firebase):
```dart
// In lib/config/app_config.dart, comment out Firebase temporarily:
static Future<void> initialize() async {
  // await Firebase.initializeApp();  // Comment this out
  await Supabase.initialize(...);
}
```

**Proper Fix** (Recommended):
1. Run: `flutterfire configure` (interactive - select your Firebase project)
2. Or manually set up Firebase (see FIREBASE_SETUP.md)

### 2. Fix Auth Service Bug 🐛
**File**: `lib/services/auth_service.dart:22`

**Issue**: Unnecessary null check that causes dead code

**Fix needed**: Remove the null check since `.single()` never returns null (throws exception instead)

## 🟡 Important - For Full Functionality

### 3. Resident ID Lookup in Visitor Registration
**File**: `lib/screens/guard/register_visitor_screen.dart`

**Issue**: `residentId = ''` is hardcoded

**Fix**: Use the Supabase function we created:
```dart
// Get resident ID from apartment number
final residentResponse = await _supabase.rpc(
  'get_resident_id_by_apartment',
  params: {
    'p_building_id': buildingId,
    'p_apartment_number': _apartmentController.text.trim(),
  },
);
final residentId = residentResponse as String?;
if (residentId == null) {
  throw Exception('No resident found for this apartment');
}
```

### 4. Image Upload to Firebase Storage
**File**: `lib/screens/guard/register_visitor_screen.dart`

**Issue**: Currently stores local file path instead of uploading

**Fix needed**: Implement Firebase Storage upload before creating visitor

### 5. Test User Creation
**Action**: Create a test admin user in Supabase

Run in Supabase SQL Editor:
```sql
INSERT INTO users (
  phone_number, 
  role, 
  password_hash, 
  is_password_changed,
  is_active,
  created_at
) VALUES (
  '1234567890',  -- Your test phone number
  'admin',
  'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',  -- SHA-256 of '123456'
  false,
  true,
  NOW()
);
```

Then login with:
- Phone: `1234567890`
- Password: `123456` (last 6 digits)

## 🟢 Nice to Have - Code Cleanup

### 6. Remove Unused Imports
Several files have unused imports (warnings only, won't break app)

### 7. Fix BuildContext Usage
Some async gaps with BuildContext (info warnings, should fix for production)

## 📋 Quick Action Items

**To get app running NOW:**
1. ✅ Supabase SQL executed (DONE)
2. ⚠️ Comment out Firebase init temporarily OR configure Firebase
3. 🐛 Fix auth_service.dart null check
4. ✅ Create test user in Supabase
5. ✅ Run `flutter run`

**Priority order:**
1. Fix Firebase (or comment it out) - **CRITICAL**
2. Fix auth service bug - **CRITICAL**
3. Create test user - **NEEDED FOR TESTING**
4. Fix resident ID lookup - **FOR FUNCTIONALITY**
5. Implement image upload - **FOR FUNCTIONALITY**

## 🎯 Current Status

- **Database**: ✅ Ready
- **Models**: ✅ Ready
- **Services**: ⚠️ Need minor fixes
- **Firebase**: ❌ Not configured
- **App**: ⚠️ Will crash on startup (Firebase issue)

## Next Command to Run

```bash
# Option 1: Configure Firebase properly
export PATH="$PATH:$HOME/.pub-cache/bin"
flutterfire configure

# Option 2: Test without Firebase (temporary)
# Comment out Firebase.initializeApp() in app_config.dart
flutter run
```

