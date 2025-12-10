import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/visitor_model.dart';
import 'fcm_token_service.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final SupabaseClient _supabase = Supabase.instance.client;
  final FCMTokenService _fcmTokenService = FCMTokenService();

  /// Initialize FCM
  Future<void> initialize() async {
    // Initialize FCM token service (handles token storage automatically)
    await _fcmTokenService.initializeAndStoreToken();
    
    // Set up token refresh listener
    _fcmTokenService.listenForTokenRefresh();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
  }

  /// Send notification to resident about new visitor
  Future<void> notifyResidentAboutVisitor(
    String residentId,
    VisitorModel visitor,
  ) async {
    try {
      // Always store notification in database (even if FCM token is missing)
      await _supabase.from('notifications').insert({
        'user_id': residentId,
        'title': 'New Visitor Request',
        'body': '${visitor.visitorName} wants to visit your apartment ${visitor.apartmentNumber}',
        'type': 'visitor_request',
        'data': visitor.toJson(),
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });

      print('Notification stored for resident: $residentId');

      // Get resident's FCM token for push notification
      try {
        final userResponse = await _supabase
            .from('users')
            .select('fcm_token, name')
            .eq('id', residentId)
            .single();

        final fcmToken = userResponse['fcm_token'] as String?;
        print('📱 FCM Token for resident $residentId: ${fcmToken ?? "null"}');
        
        if (fcmToken != null && fcmToken.isNotEmpty) {
          // Send FCM push notification via Supabase Edge Function
          try {
            print('📤 Sending FCM push notification to token: $fcmToken');
            await _sendFCMNotification(
              token: fcmToken,
              title: 'New Visitor Request',
              body: '${visitor.visitorName} wants to visit your apartment ${visitor.apartmentNumber}',
              data: {
                'type': 'visitor_request',
                'visitor_id': visitor.id,
                'resident_id': residentId,
              },
            );
            print('✅ FCM push notification sent to resident');
          } catch (e) {
            print('❌ Failed to send FCM push notification: $e');
            // Continue - notification is already stored in DB
          }
        } else {
          print('⚠️ No FCM token for resident, notification stored in DB only');
        }
      } catch (e) {
        print('❌ Error fetching FCM token: $e');
        // Continue anyway - notification is already stored in DB
      }
    } catch (e) {
      print('Failed to send notification: $e');
      rethrow; // Re-throw so caller knows it failed
    }
  }

  /// Send notification about visitor approval/rejection
  Future<void> notifyGuardAboutApproval(
    String guardId,
    VisitorModel visitor,
    bool approved,
  ) async {
    try {
      // Store notification in database
      await _supabase.from('notifications').insert({
        'user_id': guardId,
        'title': approved ? 'Visitor Approved' : 'Visitor Rejected',
        'body': '${visitor.visitorName} has been ${approved ? 'approved' : 'rejected'}',
        'type': 'visitor_approval',
        'data': visitor.toJson(),
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Get guard's FCM token and send push notification
      try {
        final userResponse = await _supabase
            .from('users')
            .select('fcm_token')
            .eq('id', guardId)
            .single();

        final fcmToken = userResponse['fcm_token'] as String?;
        print('📱 FCM Token for guard $guardId: ${fcmToken ?? "null"}');
        
        if (fcmToken != null && fcmToken.isNotEmpty) {
          print('📤 Sending FCM push notification to guard token: $fcmToken');
          await _sendFCMNotification(
            token: fcmToken,
            title: approved ? 'Visitor Approved' : 'Visitor Rejected',
            body: '${visitor.visitorName} has been ${approved ? 'approved' : 'rejected'}',
            data: {
              'type': 'visitor_approval',
              'visitor_id': visitor.id,
              'approved': approved.toString(),
            },
          );
          print('✅ FCM push notification sent to guard');
        } else {
          print('⚠️ No FCM token for guard, notification stored in DB only');
        }
      } catch (e) {
        print('❌ Failed to send FCM push to guard: $e');
      }
    } catch (e) {
      print('Failed to send notification: $e');
    }
  }

  /// Send FCM notification via Supabase Edge Function
  Future<void> _sendFCMNotification({
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      print('📤 Calling edge function with FCM token: $token');
      print('📤 Token length: ${token.length}');
      print('📤 Token preview: ${token.substring(0, 30)}...${token.substring(token.length - 10)}');
      
      // Call Supabase Edge Function to send FCM notification
      final response = await _supabase.functions.invoke(
        'send-fcm-notification',
        body: {
          'token': token,
          'title': title,
          'body': body,
          'data': data ?? {},
        },
      );

      print('📥 Edge function response status: ${response.status}');
      print('📥 Edge function response data: ${response.data}');

      if (response.status != 200) {
        final errorData = response.data;
        print('❌ Edge function error: $errorData');
        throw Exception('Edge function returned status: ${response.status}, error: $errorData');
      }

      final responseData = response.data;
      if (responseData is Map && responseData['success'] == true) {
        print('✅ FCM notification sent successfully via edge function (method: ${responseData['method'] ?? 'unknown'})');
        print('📱 Message ID: ${responseData['messageId'] ?? 'N/A'}');
      } else {
        print('⚠️ Edge function returned 200 but success=false: $responseData');
      }
    } catch (e) {
      print('❌ Error calling FCM edge function: $e');
      print('📱 FCM Token used: $token');
      print('Stack trace: ${StackTrace.current}');
      // If edge function doesn't exist or fails, we can't send push notification
      // but notification is already stored in DB, so user will see it in-app
      rethrow; // Re-throw so caller knows it failed
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('Foreground message received: ${message.notification?.title}');
    print('Message data: ${message.data}');
    
    // Show local notification when app is in foreground
    // Note: You may want to use flutter_local_notifications package for better UX
    // For now, we'll just log it - the notification is already stored in DB
  }

  /// Handle background messages
  void _handleBackgroundMessage(RemoteMessage message) {
    print('Background message: ${message.notification?.title}');
    // Navigate to relevant screen
  }

  /// Get notifications for user
  Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }
}

