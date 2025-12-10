// Supabase Edge Function to send FCM push notifications
// Uses Firebase Service Account for authentication with FCM v1 API

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { encode as base64UrlEncode } from "https://deno.land/std@0.168.0/encoding/base64url.ts"
import { encode as hexEncode } from "https://deno.land/std@0.168.0/encoding/hex.ts"

interface ServiceAccount {
  type: string
  project_id: string
  private_key_id: string
  private_key: string
  client_email: string
  client_id: string
  token_uri: string
}

// Get OAuth2 access token using service account
async function getAccessToken(serviceAccount: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000)
  
  // Create JWT claim
  const claim = {
    iss: serviceAccount.client_email,
    sub: serviceAccount.client_email,
    aud: serviceAccount.token_uri,
    iat: now,
    exp: now + 3600,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
  }

  // Create JWT header
  const header = {
    alg: 'RS256',
    typ: 'JWT',
  }

  // Encode header and claim
  const encodedHeader = base64UrlEncode(JSON.stringify(header))
  const encodedClaim = base64UrlEncode(JSON.stringify(claim))
  const signatureInput = `${encodedHeader}.${encodedClaim}`

  // Sign JWT with private key using Web Crypto API
  const privateKeyPem = serviceAccount.private_key
    .replace(/\\n/g, '\n')
    .replace('-----BEGIN PRIVATE KEY-----', '')
    .replace('-----END PRIVATE KEY-----', '')
    .trim()

  // Decode base64 private key
  const keyData = Uint8Array.from(atob(privateKeyPem), c => c.charCodeAt(0))
  
  // Import private key
  const cryptoKey = await crypto.subtle.importKey(
    'pkcs8',
    keyData,
    {
      name: 'RSASSA-PKCS1-v1_5',
      hash: 'SHA-256',
    },
    false,
    ['sign']
  )

  // Sign the JWT
  const signature = await crypto.subtle.sign(
    { name: 'RSASSA-PKCS1-v1_5' },
    cryptoKey,
    new TextEncoder().encode(signatureInput)
  )

  // Encode signature as base64url
  const encodedSignature = base64UrlEncode(new Uint8Array(signature))
  const jwt = `${signatureInput}.${encodedSignature}`

  // Exchange JWT for access token
  const tokenResponse = await fetch(serviceAccount.token_uri, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  })

  if (!tokenResponse.ok) {
    const error = await tokenResponse.text()
    throw new Error(`Failed to get access token: ${error}`)
  }

  const tokenData = await tokenResponse.json()
  return tokenData.access_token
}

serve(async (req) => {
  try {
    const { token, title, body, data } = await req.json()

    if (!token) {
      return new Response(
        JSON.stringify({ error: 'FCM token is required' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } }
      )
    }

    const SERVICE_ACCOUNT_JSON = Deno.env.get('FIREBASE_SERVICE_ACCOUNT') || ''
    const FCM_SERVER_KEY = Deno.env.get('FCM_SERVER_KEY') || ''
    
    // Try v1 API with service account first
    if (SERVICE_ACCOUNT_JSON) {
      try {
        let serviceAccount: ServiceAccount
        try {
          serviceAccount = JSON.parse(SERVICE_ACCOUNT_JSON)
        } catch (e) {
          console.error('Failed to parse service account JSON:', e)
          throw new Error('Invalid service account JSON format')
        }

        // Get OAuth2 access token
        let accessToken: string
        try {
          accessToken = await getAccessToken(serviceAccount)
        } catch (e) {
          console.error('Failed to get access token:', e)
          throw e
        }
        
        const projectId = serviceAccount.project_id

        // Send FCM notification using v1 API
        const fcmResponse = await fetch(
          `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
          {
            method: 'POST',
            headers: {
              'Authorization': `Bearer ${accessToken}`,
              'Content-Type': 'application/json',
            },
            body: JSON.stringify({
              message: {
                token: token,
                notification: {
                  title: title,
                  body: body,
                },
                data: Object.fromEntries(
                  Object.entries(data || {}).map(([k, v]) => [k, String(v)])
                ),
                android: {
                  priority: 'high',
                },
                apns: {
                  headers: {
                    'apns-priority': '10',
                  },
                },
              },
            }),
          }
        )

        const fcmResult = await fcmResponse.json()

        if (fcmResponse.ok) {
          return new Response(
            JSON.stringify({ success: true, messageId: fcmResult.name, method: 'v1' }),
            { status: 200, headers: { 'Content-Type': 'application/json' } }
          )
        } else {
          console.error('FCM v1 API failed:', fcmResult)
          // Fall through to legacy API if available
        }
      } catch (e) {
        console.error('FCM v1 API error:', e)
        // Fall through to legacy API if available
      }
    }

    // Fallback to legacy API if v1 fails or service account not available
    if (FCM_SERVER_KEY) {
      console.log('Using legacy FCM API')
      const fcmResponse = await fetch('https://fcm.googleapis.com/fcm/send', {
        method: 'POST',
        headers: {
          'Authorization': `key=${FCM_SERVER_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          to: token,
          notification: {
            title: title,
            body: body,
          },
          data: data || {},
          priority: 'high',
        }),
      })

      const fcmResult = await fcmResponse.json()

      if (fcmResponse.ok) {
        return new Response(
          JSON.stringify({ success: true, messageId: fcmResult.message_id, method: 'legacy' }),
          { status: 200, headers: { 'Content-Type': 'application/json' } }
        )
      } else {
        return new Response(
          JSON.stringify({ 
            error: 'FCM send failed (legacy API)', 
            details: fcmResult,
            status: fcmResponse.status 
          }),
          { status: fcmResponse.status, headers: { 'Content-Type': 'application/json' } }
        )
      }
    }

    // No credentials available
    return new Response(
      JSON.stringify({ 
        error: 'No FCM credentials configured. Set either FIREBASE_SERVICE_ACCOUNT or FCM_SERVER_KEY secret.' 
      }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    )
  } catch (error) {
    console.error('Edge function error:', error)
    return new Response(
      JSON.stringify({ 
        error: error.message, 
        stack: error.stack,
        name: error.name 
      }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    )
  }
})
