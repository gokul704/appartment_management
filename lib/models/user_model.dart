import 'package:json_annotation/json_annotation.dart';
import '../utils/date_time_converter.dart';

part 'user_model.g.dart';

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('resident')
  resident,
  @JsonValue('guard')
  guard,
}

@JsonSerializable(explicitToJson: true)
class UserModel {
  final String id;
  @JsonKey(name: 'phone_number')
  final String phoneNumber;
  final String? name;
  final UserRole role;
  @JsonKey(name: 'apartment_number')
  final String? apartmentNumber;
  @JsonKey(name: 'building_id')
  final String? buildingId;
  @JsonKey(name: 'is_password_changed')
  final bool isPasswordChanged;
  @JsonKey(name: 'created_at')
  @DateTimeConverter()
  final DateTime createdAt;
  @JsonKey(name: 'last_login_at')
  @NullableDateTimeConverter()
  final DateTime? lastLoginAt;
  @JsonKey(name: 'fcm_token')
  final String? fcmToken;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'profile_image_url')
  final String? profileImageUrl;

  UserModel({
    required this.id,
    required this.phoneNumber,
    this.name,
    required this.role,
    this.apartmentNumber,
    this.buildingId,
    this.isPasswordChanged = false,
    required this.createdAt,
    this.lastLoginAt,
    this.fcmToken,
    this.isActive = true,
    this.profileImageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? phoneNumber,
    String? name,
    UserRole? role,
    String? apartmentNumber,
    String? buildingId,
    bool? isPasswordChanged,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? fcmToken,
    bool? isActive,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      role: role ?? this.role,
      apartmentNumber: apartmentNumber ?? this.apartmentNumber,
      buildingId: buildingId ?? this.buildingId,
      isPasswordChanged: isPasswordChanged ?? this.isPasswordChanged,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      fcmToken: fcmToken ?? this.fcmToken,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}

