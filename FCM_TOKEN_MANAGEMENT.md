# FCM Token Management System

## ✅ Implemented

A comprehensive FCM (Firebase Cloud Messaging) token management system that automatically stores device tokens when they're not found.

## How It Works

### 1. Automatic Token Storage
- **On App Launch**: Token is retrieved and stored locally if user not logged in
- **On Login**: Token is automatically stored in Supabase for the logged-in user
- **On Password Change**: Token is stored after first login password change
- **Token Refresh**: Automatically updates token in Supabase when FCM refreshes it

### 2. Token Storage Flow

```
App Launch
  ↓
Get FCM Token
  ↓
User Logged In?
  ├─ Yes → Store in Supabase (if not already stored)
  └─ No → Store locally for later
  ↓
After Login
  ↓
Store local token → Supabase
Get fresh token → Supabase
  ↓
Set up refresh listener
```

### 3. Key Features

- ✅ **Automatic Detection**: Checks if token exists in Supabase
- ✅ **Local Storage**: Stores token locally when user not logged in
- ✅ **Auto-Update**: Updates Supabase when token changes
- ✅ **Refresh Handling**: Listens for FCM token refresh events
- ✅ **Error Handling**: Non-blocking, app works even if FCM fails

## Files Created/Modified

### New File
- `lib/services/fcm_token_service.dart` - Complete FCM token management service

### Modified Files
- `lib/screens/login_screen.dart` - Stores token after login
- `lib/screens/splash_screen.dart` - Initializes token on app launch
- `lib/screens/change_password_screen.dart` - Stores token after password change
- `lib/services/notification_service.dart` - Uses FCM token service

## Usage

The system works automatically. No manual intervention needed:

1. **App Launch**: Token is retrieved and stored
2. **User Login**: Token is automatically linked to user account
3. **Token Refresh**: Automatically updated when FCM refreshes token

## Methods Available

### `FCMTokenService`

- `initializeAndStoreToken()` - Initialize and store token (called on app launch)
- `ensureTokenStoredForUser(userId)` - Ensure token is stored for specific user
- `storeLocalTokenAfterLogin(userId)` - Store locally stored token after login
- `listenForTokenRefresh()` - Set up listener for token refresh events
- `getCurrentToken()` - Get current FCM token
- `hasTokenStored(userId)` - Check if user has token stored

## Database

Tokens are stored in the `users` table:
- Column: `fcm_token` (TEXT, nullable)
- Updated automatically when token changes
- Used for sending push notifications

## Testing

To verify token is stored:

1. Login to the app
2. Check Supabase `users` table
3. Verify `fcm_token` column has a value
4. Token should update automatically if FCM refreshes it

## Notes

- Token storage is non-blocking (won't crash app if it fails)
- Token is stored locally first, then synced to Supabase after login
- Token refresh is handled automatically
- Works even if Firebase is not fully configured (gracefully fails)

