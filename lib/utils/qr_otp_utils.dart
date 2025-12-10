import 'dart:math';
import 'package:uuid/uuid.dart';

class QROTPUtils {
  static const _uuid = Uuid();

  /// Generate QR code string for visitor
  static String generateQRCode(String visitorId, String buildingId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'VISITOR:$visitorId:$buildingId:$timestamp';
  }

  /// Generate 6-digit OTP
  static String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Generate unique visitor ID
  static String generateVisitorId() {
    return _uuid.v4();
  }

  /// Calculate expiry time (30 minutes from now)
  static DateTime calculateExpiry() {
    return DateTime.now().add(const Duration(minutes: 30));
  }

  /// Check if QR code or OTP is expired
  static bool isExpired(DateTime? expiryTime) {
    if (expiryTime == null) return true;
    return DateTime.now().isAfter(expiryTime);
  }
}

