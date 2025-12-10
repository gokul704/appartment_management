import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/building_model.dart';

class BuildingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get all buildings
  Future<List<BuildingModel>> getAllBuildings() async {
    try {
      final response = await _supabase
          .from('buildings')
          .select()
          .order('name', ascending: true);

      return (response as List)
          .map((json) => BuildingModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch buildings: $e');
    }
  }

  /// Create a new building
  Future<BuildingModel> createBuilding({
    required String name,
    required String address,
    String? city,
    String? state,
    String? pincode,
    required int totalApartments,
    String? adminId,
  }) async {
    try {
      final response = await _supabase
          .from('buildings')
          .insert({
            'name': name,
            'address': address,
            'city': city,
            'state': state,
            'pincode': pincode,
            'total_apartments': totalApartments,
            'admin_id': adminId,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      return BuildingModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create building: $e');
    }
  }

  /// Get building by ID
  Future<BuildingModel?> getBuildingById(String buildingId) async {
    try {
      final response = await _supabase
          .from('buildings')
          .select()
          .eq('id', buildingId)
          .single();

      return BuildingModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}

