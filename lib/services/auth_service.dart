import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../utils/password_utils.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Sign in with phone number and password
  Future<UserModel?> signIn(String phoneNumber, String password) async {
    try {
      // Hash the password
      final hashedPassword = PasswordUtils.hashPassword(password);

      // Query user from Supabase
      final response = await _supabase
          .from('users')
          .select()
          .eq('phone_number', phoneNumber)
          .eq('password_hash', hashedPassword)
          .single();

      final user = UserModel.fromJson(response);
      
      // Check if password needs to be changed
      if (!user.isPasswordChanged) {
        return user; // Return user but indicate password change needed
      }

      // Update last login
      await _supabase
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()})
          .eq('id', user.id);

      return user;
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  /// Change password
  Future<void> changePassword(String userId, String oldPassword, String newPassword) async {
    try {
      // Get current user
      final response = await _supabase
          .from('users')
          .select('password_hash')
          .eq('id', userId)
          .single();

      final currentHash = response['password_hash'] as String;
      final oldHash = PasswordUtils.hashPassword(oldPassword);

      // Verify old password
      if (currentHash != oldHash) {
        throw Exception('Current password is incorrect');
      }

      // Update password
      final newHash = PasswordUtils.hashPassword(newPassword);
      await _supabase
          .from('users')
          .update({
            'password_hash': newHash,
            'is_password_changed': true,
          })
          .eq('id', userId);
    } catch (e) {
      throw Exception('Password change failed: $e');
    }
  }

  /// Create user (Admin only)
  Future<UserModel> createUser({
    required String phoneNumber,
    required UserRole role,
    String? name,
    String? apartmentNumber,
    String? buildingId,
  }) async {
    try {
      // Generate default password
      final defaultPassword = PasswordUtils.generateDefaultPassword(phoneNumber);
      final hashedPassword = PasswordUtils.hashPassword(defaultPassword);

      // Create user
      final response = await _supabase
          .from('users')
          .insert({
            'phone_number': phoneNumber,
            'name': name,
            'role': role.name,
            'apartment_number': apartmentNumber,
            'building_id': buildingId,
            'password_hash': hashedPassword,
            'is_password_changed': false,
            'is_active': true,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('User creation failed: $e');
    }
  }

  /// Get current user
  Future<UserModel?> getCurrentUser(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Update FCM token
  Future<void> updateFCMToken(String userId, String fcmToken) async {
    try {
      await _supabase
          .from('users')
          .update({'fcm_token': fcmToken})
          .eq('id', userId);
    } catch (e) {
      throw Exception('FCM token update failed: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    // Clear any local storage if needed
    // Supabase handles session management
  }
}

