# Set Firebase Service Account Secret in Supabase

## ✅ Edge Function Updated!

The edge function has been updated to use your Firebase Service Account with FCM v1 API (more secure and modern).

## 🔑 Set the Secret

You need to set the **entire service account JSON** as a secret in Supabase.

### Option 1: Using Supabase Dashboard (Recommended)

1. Go to [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project
3. Go to **Edge Functions** → **Secrets**
4. Click **Add Secret** or **New Secret**
5. **Name**: `FIREBASE_SERVICE_ACCOUNT`
6. **Value**: Paste your **Firebase Service Account JSON** (obtained from Firebase Console → Project Settings → Service Accounts → Generate New Private Key):

```json
{
  "type": "service_account",
  "project_id": "your-project-id",
  "private_key_id": "your-private-key-id",
  "private_key": "-----BEGIN PRIVATE KEY-----\nYOUR_PRIVATE_KEY_HERE\n-----END PRIVATE KEY-----\n",
  "client_email": "firebase-adminsdk-xxxxx@your-project.iam.gserviceaccount.com",
  "client_id": "your-client-id",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/...",
  "universe_domain": "googleapis.com"
}
```

**⚠️ Security Note**: Never commit your actual service account JSON to version control. Only use it as a Supabase secret.

7. Click **Save**

### Option 2: Using Supabase CLI

```bash
# Set the secret (paste the entire JSON as one line)
supabase secrets set FIREBASE_SERVICE_ACCOUNT='{"type":"service_account","project_id":"your-project-id",...}'
```

**Important**: The entire JSON must be on one line when using CLI, or escape it properly.

## ✅ Verify

After setting the secret:

1. **Test by creating a visitor**:
   - Guard creates a visitor
   - Resident should receive push notification

2. **Check Edge Function logs**:
   - Supabase Dashboard → Edge Functions → `send-fcm-notification` → Logs
   - Should see successful sends

3. **Check for errors**:
   - If you see "Firebase service account not configured", the secret wasn't set correctly
   - If you see JWT/authentication errors, check the service account JSON format

## 🎯 What Changed

- ✅ Edge Function now uses **FCM v1 API** (modern, secure)
- ✅ Uses **Service Account** instead of legacy Server Key
- ✅ Better error handling and logging
- ✅ Supports both Android and iOS notifications

## Current Status

- ✅ Edge Function: Deployed (Version 2)
- ✅ Notification Service: Updated to call edge function
- ⚠️ **FIREBASE_SERVICE_ACCOUNT Secret**: **Needs to be set** (see above)

Once you set the `FIREBASE_SERVICE_ACCOUNT` secret with your service account JSON, push notifications will work!

