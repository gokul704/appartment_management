# Push Notification Fix - Quick Setup

## ✅ What I Fixed

1. **Added Legacy API Fallback**: The edge function now tries FCM v1 API first, then falls back to the simpler legacy API
2. **Better Error Logging**: More detailed error messages in edge function logs
3. **Dual Support**: Works with either Service Account OR Legacy Server Key

## 🔑 Setup Options (Choose ONE)

### Option 1: Use Legacy Server Key (EASIER - Recommended)

1. **Get Firebase Server Key**:
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Project: `appaertment-management`
   - Settings → Cloud Messaging
   - Copy the **Server Key** (under "Cloud Messaging API (Legacy)")

2. **Set in Supabase**:
   - Supabase Dashboard → Edge Functions → Secrets
   - Add Secret:
     - **Name**: `FCM_SERVER_KEY`
     - **Value**: Your Server Key (starts with `AAAA...`)

### Option 2: Use Service Account (More Secure)

1. **Set Service Account JSON**:
   - Supabase Dashboard → Edge Functions → Secrets
   - Add Secret:
     - **Name**: `FIREBASE_SERVICE_ACCOUNT`
     - **Value**: The entire JSON you provided earlier

## ✅ Test It

1. **Create a visitor** (as guard)
2. **Check resident's device** - should receive push notification
3. **Check Edge Function logs**:
   - Supabase Dashboard → Edge Functions → `send-fcm-notification` → Logs
   - Should see "Using legacy FCM API" or "v1" method

## 🔍 Troubleshooting

### If still not working:

1. **Check Edge Function Logs**:
   - Look for error messages
   - Should see which API method was used

2. **Verify FCM Token**:
   - Check `users` table - `fcm_token` column should have values
   - Token format: `xxxxx:APA91b...`

3. **Check App Permissions**:
   - iOS: Settings → Your App → Notifications (should be enabled)
   - Android: Should be enabled by default

4. **Test with Legacy API**:
   - Use Option 1 (Server Key) - it's simpler and more reliable

## Current Status

- ✅ Edge Function: Deployed (Version 4) with fallback
- ✅ FCM Tokens: Stored in database
- ✅ Notifications: Being created
- ⚠️ **Secret**: Needs to be set (choose Option 1 or 2 above)

**Recommendation**: Use **Option 1 (Legacy Server Key)** - it's simpler and more reliable!

