import 'package:json_annotation/json_annotation.dart';
import '../utils/date_time_converter.dart';

part 'building_model.g.dart';

@JsonSerializable(explicitToJson: true)
class BuildingModel {
  final String id;
  final String name;
  final String address;
  final String? city;
  final String? state;
  final String? pincode;
  @JsonKey(name: 'total_apartments')
  final int totalApartments;
  @JsonKey(name: 'admin_id')
  final String? adminId;
  final Map<String, dynamic>? settings;
  @JsonKey(name: 'created_at')
  @DateTimeConverter()
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  @NullableDateTimeConverter()
  final DateTime? updatedAt;

  BuildingModel({
    required this.id,
    required this.name,
    required this.address,
    this.city,
    this.state,
    this.pincode,
    required this.totalApartments,
    this.adminId,
    this.settings,
    required this.createdAt,
    this.updatedAt,
  });

  factory BuildingModel.fromJson(Map<String, dynamic> json) =>
      _$BuildingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BuildingModelToJson(this);
}

