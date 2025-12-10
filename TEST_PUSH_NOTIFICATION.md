# Test Push Notification - Debugging Steps

## Current Status
✅ FCM Tokens: Stored in database (all users have tokens)
✅ Notifications: Being created in database
❌ Push Notifications: Not being received

## Debugging Steps

### Step 1: Check if Secret is Set

1. Go to Supabase Dashboard → Edge Functions → Secrets
2. Verify `FIREBASE_SERVICE_ACCOUNT` secret exists
3. If not set, follow instructions in `SET_FCM_SECRET.md`

### Step 2: Test Edge Function Directly

Run this SQL query in Supabase SQL Editor to test the edge function:

```sql
-- Test the edge function with a real FCM token
SELECT 
  net.http_post(
    url := 'https://YOUR_PROJECT_REF.supabase.co/functions/v1/send-fcm-notification',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer YOUR_ANON_KEY'
    ),
    body := jsonb_build_object(
      'token', 'YOUR_FCM_TOKEN_HERE',
      'title', 'Test Notification',
      'body', 'This is a test',
      'data', jsonb_build_object('type', 'test')
    )
  ) AS response;
```

Replace:
- `YOUR_PROJECT_REF` with your Supabase project reference
- `YOUR_ANON_KEY` with your Supabase anon key
- `YOUR_FCM_TOKEN_HERE` with a real FCM token from the users table

### Step 3: Check Edge Function Logs

1. Go to Supabase Dashboard → Edge Functions → `send-fcm-notification`
2. Click on "Logs" tab
3. Look for any errors

### Step 4: Check App Logs

When creating a visitor, check the Flutter app console for:
- "FCM push notification sent to resident"
- "Error calling FCM edge function: ..."
- "Edge function error: ..."

### Step 5: Verify FCM Token Format

FCM tokens should look like:
```
famA66pVQ8KPUbl_vUEqyi:APA91bEM0l0MSePIG1uy7lJSJPBSNbpNpT5l7akwrQaS980cssePb-CsKPc4lEum881H-A3m06xFDPpgcrgsK1AZZ8lWrAPGmaadBpIico37Cnsfg8HSZhY
```

### Step 6: Test with Legacy API (Fallback)

If the v1 API doesn't work, we can fall back to the legacy API using the Server Key.

