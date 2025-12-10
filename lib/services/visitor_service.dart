import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/visitor_model.dart';
import '../utils/qr_otp_utils.dart';

class VisitorService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Create a new visitor entry
  Future<VisitorModel> createVisitor({
    required String buildingId,
    required String apartmentNumber,
    required String residentId,
    String? guardId,
    required String visitorName,
    String? visitorPhone,
    String? visitorEmail,
    String? purpose,
    DateTime? expectedArrivalTime,
    String? photoUrl,
    String? vehicleNumber,
    String? vehicleType,
    String? notes,
  }) async {
    try {
      final visitorId = QROTPUtils.generateVisitorId();
      final qrCode = QROTPUtils.generateQRCode(visitorId, buildingId);
      final otp = QROTPUtils.generateOTP();
      final expiry = QROTPUtils.calculateExpiry();

      final response = await _supabase
          .from('visitors')
          .insert({
            'id': visitorId,
            'building_id': buildingId,
            'apartment_number': apartmentNumber,
            'resident_id': residentId,
            'guard_id': guardId,
            'visitor_name': visitorName,
            'visitor_phone': visitorPhone,
            'visitor_email': visitorEmail,
            'purpose': purpose,
            'status': VisitorStatus.pending.name,
            'visit_date': DateTime.now().toIso8601String(),
            'expected_arrival_time': expectedArrivalTime?.toIso8601String(),
            'qr_code': qrCode,
            'otp': otp,
            'qr_code_expiry': expiry.toIso8601String(),
            'otp_expiry': expiry.toIso8601String(),
            'photo_url': photoUrl,
            'vehicle_number': vehicleNumber,
            'vehicle_type': vehicleType,
            'is_frequent_visitor': false,
            'notes': notes,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      return VisitorModel.fromJson(response);
    } catch (e) {
      throw Exception('Visitor creation failed: $e');
    }
  }

  /// Get visitors for a resident
  Future<List<VisitorModel>> getVisitorsForResident(String residentId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .select()
          .eq('resident_id', residentId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => VisitorModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch visitors: $e');
    }
  }

  /// Get pending visitors for a resident
  Future<List<VisitorModel>> getPendingVisitors(String residentId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .select()
          .eq('resident_id', residentId)
          .eq('status', VisitorStatus.pending.name)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => VisitorModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch pending visitors: $e');
    }
  }

  /// Approve visitor
  Future<VisitorModel> approveVisitor(String visitorId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .update({
            'status': VisitorStatus.approved.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', visitorId)
          .select()
          .single();

      return VisitorModel.fromJson(response);
    } catch (e) {
      throw Exception('Visitor approval failed: $e');
    }
  }

  /// Reject visitor
  Future<VisitorModel> rejectVisitor(String visitorId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .update({
            'status': VisitorStatus.rejected.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', visitorId)
          .select()
          .single();

      return VisitorModel.fromJson(response);
    } catch (e) {
      throw Exception('Visitor rejection failed: $e');
    }
  }

  /// Check in visitor
  Future<VisitorModel> checkInVisitor(String visitorId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .update({
            'status': VisitorStatus.checkedIn.name,
            'check_in_time': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', visitorId)
          .select()
          .single();

      return VisitorModel.fromJson(response);
    } catch (e) {
      throw Exception('Check-in failed: $e');
    }
  }

  /// Check out visitor
  Future<VisitorModel> checkOutVisitor(String visitorId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .update({
            'status': VisitorStatus.checkedOut.name,
            'check_out_time': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', visitorId)
          .select()
          .single();

      return VisitorModel.fromJson(response);
    } catch (e) {
      throw Exception('Check-out failed: $e');
    }
  }

  /// Get today's visitors
  Future<List<VisitorModel>> getTodaysVisitors(String buildingId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await _supabase
          .from('visitors')
          .select()
          .eq('building_id', buildingId)
          .gte('visit_date', startOfDay.toIso8601String())
          .lt('visit_date', endOfDay.toIso8601String())
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => VisitorModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch today\'s visitors: $e');
    }
  }

  /// Verify QR code
  Future<VisitorModel?> verifyQRCode(String qrCode) async {
    try {
      final response = await _supabase
          .from('visitors')
          .select()
          .eq('qr_code', qrCode)
          .single();

      final visitor = VisitorModel.fromJson(response);
      
      // Check if QR code is expired
      if (visitor.qrCodeExpiry != null && 
          DateTime.now().isAfter(visitor.qrCodeExpiry!)) {
        // Update status to expired
        await _supabase
            .from('visitors')
            .update({'status': VisitorStatus.expired.name})
            .eq('id', visitor.id);
        return null;
      }

      return visitor;
    } catch (e) {
      return null;
    }
  }

  /// Verify OTP
  Future<VisitorModel?> verifyOTP(String otp, String buildingId) async {
    try {
      final response = await _supabase
          .from('visitors')
          .select()
          .eq('otp', otp)
          .eq('building_id', buildingId)
          .single();

      final visitor = VisitorModel.fromJson(response);
      
      // Check if OTP is expired
      if (visitor.otpExpiry != null && 
          DateTime.now().isAfter(visitor.otpExpiry!)) {
        // Update status to expired
        await _supabase
            .from('visitors')
            .update({'status': VisitorStatus.expired.name})
            .eq('id', visitor.id);
        return null;
      }

      return visitor;
    } catch (e) {
      return null;
    }
  }

  /// Mark visitor as frequent
  Future<void> markAsFrequentVisitor(String visitorId) async {
    try {
      await _supabase
          .from('visitors')
          .update({
            'is_frequent_visitor': true,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', visitorId);
    } catch (e) {
      throw Exception('Failed to mark as frequent visitor: $e');
    }
  }
}

