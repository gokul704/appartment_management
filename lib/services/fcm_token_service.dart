import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class FCMTokenService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final SupabaseClient _supabase = Supabase.instance.client;
  final AuthService _authService = AuthService();
  static const String _storedTokenKey = 'fcm_token_stored';

  /// Initialize and ensure FCM token is stored
  Future<void> initializeAndStoreToken() async {
    try {
      // Request permission first
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Get current user ID from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId == null) {
        // User not logged in, store token locally for later
        await _storeTokenLocally();
        return;
      }

      // Check if token is already stored in Supabase
      final user = await _authService.getCurrentUser(userId);
      if (user?.fcmToken != null && user!.fcmToken!.isNotEmpty) {
        print('📱 FCM Token (from DB): ${user.fcmToken}');
        // Token already exists, but check if it's still valid
        final currentToken = await _firebaseMessaging.getToken();
        print('📱 FCM Token (current): ${currentToken ?? "null"}');
        if (currentToken != null && currentToken != user.fcmToken) {
          // Token changed, update it
          print('📱 FCM Token changed, updating in Supabase...');
          await _updateTokenInSupabase(userId, currentToken);
        } else {
          print('📱 FCM Token matches, no update needed');
        }
        return;
      }

      // Token not found, get and store it
      await _ensureTokenStored(userId);
    } catch (e) {
      print('FCM token initialization error: $e');
      // Don't throw, app should work without FCM
    }
  }

  /// Ensure FCM token is stored for logged-in user
  Future<void> ensureTokenStoredForUser(String userId) async {
    try {
      await _ensureTokenStored(userId);
    } catch (e) {
      print('Failed to store FCM token: $e');
    }
  }

  /// Internal method to ensure token is stored
  Future<void> _ensureTokenStored(String userId) async {
    try {
      // Get FCM token
      final token = await _firebaseMessaging.getToken();
      print('📱 FCM Token retrieved: ${token ?? "null"}');
      
      if (token == null) {
        print('❌ FCM token is null, cannot store');
        return;
      }

      // Check if token already exists in database
      final user = await _authService.getCurrentUser(userId);
      if (user?.fcmToken == token) {
        // Token already stored and matches
        print('📱 FCM Token already stored and matches: $token');
        return;
      }

      // Store token in Supabase
      print('📱 Storing FCM Token in Supabase for user $userId: $token');
      await _updateTokenInSupabase(userId, token);
      
      // Also store locally for reference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storedTokenKey, token);
      
      print('✅ FCM token stored successfully for user: $userId');
      print('📱 Stored FCM Token: $token');
    } catch (e) {
      print('❌ Error storing FCM token: $e');
      rethrow;
    }
  }

  /// Update token in Supabase
  Future<void> _updateTokenInSupabase(String userId, String token) async {
    try {
      print('📱 Updating FCM Token in Supabase for user $userId: $token');
      await _supabase
          .from('users')
          .update({
            'fcm_token': token,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
      print('✅ FCM Token updated in Supabase successfully');
    } catch (e) {
      print('❌ Failed to update FCM token in Supabase: $e');
      throw Exception('Failed to update FCM token in Supabase: $e');
    }
  }

  /// Store token locally (when user not logged in yet)
  Future<void> _storeTokenLocally() async {
    try {
      final token = await _firebaseMessaging.getToken();
      print('📱 FCM Token retrieved (not logged in): ${token ?? "null"}');
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_storedTokenKey, token);
        print('📱 FCM Token stored locally: $token');
      }
    } catch (e) {
      print('❌ Error storing FCM token locally: $e');
    }
  }

  /// Store locally stored token to Supabase (after login)
  Future<void> storeLocalTokenAfterLogin(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localToken = prefs.getString(_storedTokenKey);
      
      if (localToken != null) {
        // Check if user already has a token
        final user = await _authService.getCurrentUser(userId);
        if (user?.fcmToken == null || user!.fcmToken!.isEmpty) {
          // User doesn't have token, use the local one
          await _updateTokenInSupabase(userId, localToken);
          print('Stored local FCM token to Supabase after login');
        }
      }
      
      // Always try to get fresh token and update
      await _ensureTokenStored(userId);
    } catch (e) {
      print('Error storing local token after login: $e');
    }
  }

  /// Listen for token refresh and update automatically
  void listenForTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      try {
        print('🔄 FCM Token refreshed: $newToken');
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getString('user_id');
        
        if (userId != null) {
          // User is logged in, update token in Supabase
          await _updateTokenInSupabase(userId, newToken);
          print('✅ FCM token refreshed and updated in Supabase for user $userId');
        } else {
          // User not logged in, store locally
          await prefs.setString(_storedTokenKey, newToken);
          print('📱 FCM token refreshed and stored locally: $newToken');
        }
      } catch (e) {
        print('❌ Error handling token refresh: $e');
      }
    });
  }

  /// Get current FCM token
  Future<String?> getCurrentToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  /// Check if user has FCM token stored
  Future<bool> hasTokenStored(String userId) async {
    try {
      final user = await _authService.getCurrentUser(userId);
      return user?.fcmToken != null && user!.fcmToken!.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}

