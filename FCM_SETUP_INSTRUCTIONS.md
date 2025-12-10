# FCM Push Notifications Setup - Quick Guide

## ✅ Edge Function Deployed!

The Supabase Edge Function `send-fcm-notification` has been successfully deployed!

## 🔑 Required: Set FCM Server Key

To enable push notifications, you need to set the FCM Server Key as a secret in Supabase:

### Step 1: Get Firebase Server Key

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: **appaertment-management**
3. Click the ⚙️ (Settings) icon → **Project Settings**
4. Go to **Cloud Messaging** tab
5. Under **Cloud Messaging API (Legacy)**, find the **Server Key**
   - If you don't see it, click **Enable** for "Cloud Messaging API (Legacy)"
   - Copy the Server Key (it looks like: `AAAA...`)

### Step 2: Set Secret in Supabase

**Option A: Using Supabase Dashboard**
1. Go to [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project
3. Go to **Edge Functions** → **Secrets**
4. Click **Add Secret**
5. Name: `FCM_SERVER_KEY`
6. Value: Paste your Firebase Server Key
7. Click **Save**

**Option B: Using Supabase CLI**
```bash
supabase secrets set FCM_SERVER_KEY=your-server-key-here
```

## ✅ Verify Setup

After setting the secret:

1. **Test by creating a visitor**:
   - Guard creates a visitor
   - Resident should receive push notification

2. **Check Edge Function logs**:
   - Supabase Dashboard → Edge Functions → `send-fcm-notification` → Logs
   - Look for successful sends or errors

3. **Check FCM tokens**:
   - Supabase Dashboard → Table Editor → `users`
   - Verify `fcm_token` column has values

## 🔍 Troubleshooting

### "FCM server key not configured" error
- **Fix**: Set the `FCM_SERVER_KEY` secret in Supabase (see Step 2)

### "Function not found" error
- **Fix**: Edge function is deployed, but check the function name matches
- Function name should be: `send-fcm-notification`

### No push notifications received
- **Check**: FCM token exists in `users` table
- **Check**: App has notification permissions
- **Check**: Device is connected to internet
- **Check**: App is in background (foreground notifications need special handling)

### Notifications stored but no push
- **This is normal** if FCM_SERVER_KEY is not set yet
- Notifications are always stored in database
- Push notifications only work after setting the server key

## 📱 Testing

1. **Create a visitor** (as guard)
2. **Check resident's device** - should receive push notification
3. **Check Supabase logs** - Edge Function should show success
4. **Check notifications table** - notification should be stored

## Current Status

- ✅ Edge Function: Deployed
- ✅ Notification Service: Updated to call edge function
- ⚠️ FCM Server Key: **Needs to be set** (see Step 2 above)

Once you set the FCM_SERVER_KEY secret, push notifications will work automatically!

