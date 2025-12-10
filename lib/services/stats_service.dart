import 'package:supabase_flutter/supabase_flutter.dart';

class StatsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get total count of residents
  Future<int> getTotalResidents() async {
    try {
      final response = await _supabase
          .from('users')
          .select('id')
          .eq('role', 'resident')
          .eq('is_active', true);
      
      return (response as List).length;
    } catch (e) {
      print('Error fetching total residents: $e');
      return 0;
    }
  }

  /// Get total count of guards
  Future<int> getTotalGuards() async {
    try {
      final response = await _supabase
          .from('users')
          .select('id')
          .eq('role', 'guard')
          .eq('is_active', true);
      
      return (response as List).length;
    } catch (e) {
      print('Error fetching total guards: $e');
      return 0;
    }
  }

  /// Get today's visitors count
  Future<int> getTodaysVisitors() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await _supabase
          .from('visitors')
          .select('id')
          .gte('visit_date', startOfDay.toIso8601String())
          .lt('visit_date', endOfDay.toIso8601String());
      
      return (response as List).length;
    } catch (e) {
      print('Error fetching today\'s visitors: $e');
      return 0;
    }
  }

  /// Get pending approvals count
  Future<int> getPendingApprovals() async {
    try {
      final response = await _supabase
          .from('visitors')
          .select('id')
          .eq('status', 'pending');
      
      return (response as List).length;
    } catch (e) {
      print('Error fetching pending approvals: $e');
      return 0;
    }
  }
}

