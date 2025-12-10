# Push Notifications Setup Guide

## Current Status

✅ **FCM Token Management**: Working - tokens are automatically stored in Supabase
✅ **Notification Storage**: Working - notifications are stored in database
⚠️ **Push Notifications**: Requires Supabase Edge Function setup

## Why Push Notifications Aren't Working

Push notifications require a **server-side component** because:
- FCM requires a **Server Key** to send notifications
- Server keys should **never** be in client apps (security risk)
- We need a backend service (Supabase Edge Function) to send notifications

## Solution: Supabase Edge Function

I've created an Edge Function at `supabase/functions/send_fcm_notification/index.ts` that handles sending FCM push notifications.

### Step 1: Get Firebase Server Key

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: `appaertment-management`
3. Go to **Project Settings** → **Cloud Messaging**
4. Under **Cloud Messaging API (Legacy)**, copy the **Server Key**
   - If you don't see it, you may need to enable the Cloud Messaging API first

### Step 2: Deploy Supabase Edge Function

1. **Install Supabase CLI** (if not already installed):
   ```bash
   npm install -g supabase
   ```

2. **Login to Supabase**:
   ```bash
   supabase login
   ```

3. **Link your project**:
   ```bash
   supabase link --project-ref your-project-ref
   ```
   (Get project-ref from Supabase Dashboard → Settings → General)

4. **Set the FCM Server Key as environment variable**:
   ```bash
   supabase secrets set FCM_SERVER_KEY=your-server-key-here
   ```

5. **Deploy the Edge Function**:
   ```bash
   supabase functions deploy send-fcm-notification
   ```

### Step 3: Verify Setup

After deployment, the notification service will automatically call the edge function when sending notifications.

## Alternative: Test Without Edge Function

For testing purposes, you can:

1. **Check if notifications are stored in database**:
   - Go to Supabase Dashboard → Table Editor → `notifications`
   - You should see notifications being created

2. **Verify FCM tokens are stored**:
   - Go to Supabase Dashboard → Table Editor → `users`
   - Check the `fcm_token` column - it should have values

3. **Test with Firebase Console**:
   - Go to Firebase Console → Cloud Messaging
   - Click "Send test message"
   - Enter a device token from your `users` table
   - Send a test notification

## Troubleshooting

### No FCM Token
- **Check**: App logs for "FCM token stored successfully"
- **Fix**: Ensure Firebase is properly initialized
- **Fix**: Check app permissions for notifications

### Edge Function Not Found
- **Error**: "Function not found" or 404
- **Fix**: Deploy the edge function using steps above
- **Fix**: Check function name matches: `send-fcm-notification`

### Edge Function Returns Error
- **Check**: Supabase Dashboard → Edge Functions → Logs
- **Fix**: Verify FCM_SERVER_KEY secret is set correctly
- **Fix**: Check Firebase Server Key is valid

### Notifications Not Appearing
- **Check**: App is in background (foreground notifications need special handling)
- **Check**: Device notification permissions are granted
- **Check**: FCM token is valid and not expired

## Current Implementation

The notification service:
1. ✅ Stores notification in database (always works)
2. ✅ Retrieves FCM token from user record
3. ✅ Calls Supabase Edge Function to send push notification
4. ✅ Handles errors gracefully (notification still stored in DB)

## Next Steps

1. Deploy the Supabase Edge Function (see Step 2 above)
2. Set the FCM_SERVER_KEY secret
3. Test by creating a visitor - resident should receive push notification
4. Check Supabase Edge Function logs if issues occur

## Files Created

- `supabase/functions/send_fcm_notification/index.ts` - Edge Function for sending FCM
- `lib/services/notification_service.dart` - Updated to call edge function

