import 'package:json_annotation/json_annotation.dart';
import '../utils/date_time_converter.dart';

part 'visitor_model.g.dart';

enum VisitorStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('rejected')
  rejected,
  @JsonValue('checked_in')
  checkedIn,
  @JsonValue('checked_out')
  checkedOut,
  @JsonValue('expired')
  expired,
}

@JsonSerializable(explicitToJson: true)
class VisitorModel {
  final String id;
  @JsonKey(name: 'building_id')
  final String buildingId;
  @JsonKey(name: 'apartment_number')
  final String apartmentNumber;
  @JsonKey(name: 'resident_id')
  final String residentId;
  @JsonKey(name: 'guard_id')
  final String? guardId;
  @JsonKey(name: 'visitor_name')
  final String visitorName;
  @JsonKey(name: 'visitor_phone')
  final String? visitorPhone;
  @JsonKey(name: 'visitor_email')
  final String? visitorEmail;
  final String? purpose;
  final VisitorStatus status;
  @JsonKey(name: 'visit_date')
  @DateTimeConverter()
  final DateTime visitDate;
  @JsonKey(name: 'expected_arrival_time')
  @NullableDateTimeConverter()
  final DateTime? expectedArrivalTime;
  @JsonKey(name: 'check_in_time')
  @NullableDateTimeConverter()
  final DateTime? checkInTime;
  @JsonKey(name: 'check_out_time')
  @NullableDateTimeConverter()
  final DateTime? checkOutTime;
  @JsonKey(name: 'qr_code')
  final String? qrCode;
  final String? otp;
  @JsonKey(name: 'qr_code_expiry')
  @NullableDateTimeConverter()
  final DateTime? qrCodeExpiry;
  @JsonKey(name: 'otp_expiry')
  @NullableDateTimeConverter()
  final DateTime? otpExpiry;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  @JsonKey(name: 'vehicle_number')
  final String? vehicleNumber;
  @JsonKey(name: 'vehicle_type')
  final String? vehicleType;
  @JsonKey(name: 'is_frequent_visitor')
  final bool isFrequentVisitor;
  final String? notes;
  @JsonKey(name: 'created_at')
  @DateTimeConverter()
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  @NullableDateTimeConverter()
  final DateTime? updatedAt;

  VisitorModel({
    required this.id,
    required this.buildingId,
    required this.apartmentNumber,
    required this.residentId,
    this.guardId,
    required this.visitorName,
    this.visitorPhone,
    this.visitorEmail,
    this.purpose,
    this.status = VisitorStatus.pending,
    required this.visitDate,
    this.expectedArrivalTime,
    this.checkInTime,
    this.checkOutTime,
    this.qrCode,
    this.otp,
    this.qrCodeExpiry,
    this.otpExpiry,
    this.photoUrl,
    this.vehicleNumber,
    this.vehicleType,
    this.isFrequentVisitor = false,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory VisitorModel.fromJson(Map<String, dynamic> json) =>
      _$VisitorModelFromJson(json);

  Map<String, dynamic> toJson() => _$VisitorModelToJson(this);

  bool get isQrCodeValid {
    if (qrCodeExpiry == null) return false;
    return DateTime.now().isBefore(qrCodeExpiry!);
  }

  bool get isOtpValid {
    if (otpExpiry == null) return false;
    return DateTime.now().isBefore(otpExpiry!);
  }

  VisitorModel copyWith({
    String? id,
    String? buildingId,
    String? apartmentNumber,
    String? residentId,
    String? guardId,
    String? visitorName,
    String? visitorPhone,
    String? visitorEmail,
    String? purpose,
    VisitorStatus? status,
    DateTime? visitDate,
    DateTime? expectedArrivalTime,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? qrCode,
    String? otp,
    DateTime? qrCodeExpiry,
    DateTime? otpExpiry,
    String? photoUrl,
    String? vehicleNumber,
    String? vehicleType,
    bool? isFrequentVisitor,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VisitorModel(
      id: id ?? this.id,
      buildingId: buildingId ?? this.buildingId,
      apartmentNumber: apartmentNumber ?? this.apartmentNumber,
      residentId: residentId ?? this.residentId,
      guardId: guardId ?? this.guardId,
      visitorName: visitorName ?? this.visitorName,
      visitorPhone: visitorPhone ?? this.visitorPhone,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      purpose: purpose ?? this.purpose,
      status: status ?? this.status,
      visitDate: visitDate ?? this.visitDate,
      expectedArrivalTime: expectedArrivalTime ?? this.expectedArrivalTime,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      qrCode: qrCode ?? this.qrCode,
      otp: otp ?? this.otp,
      qrCodeExpiry: qrCodeExpiry ?? this.qrCodeExpiry,
      otpExpiry: otpExpiry ?? this.otpExpiry,
      photoUrl: photoUrl ?? this.photoUrl,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      isFrequentVisitor: isFrequentVisitor ?? this.isFrequentVisitor,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

