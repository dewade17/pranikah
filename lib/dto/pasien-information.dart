// patient_info_dto.dart
import 'dart:convert';

/// Gender enum sesuai API
enum Gender { lakiLaki, perempuan, unknown }

extension GenderX on Gender {
  String get apiValue {
    switch (this) {
      case Gender.lakiLaki:
        return 'LAKI_LAKI';
      case Gender.perempuan:
        return 'PEREMPUAN';
      case Gender.unknown:
      default:
        return 'UNKNOWN';
    }
  }

  static Gender fromApi(String? v) {
    switch ((v ?? '').toUpperCase()) {
      case 'LAKI_LAKI':
        return Gender.lakiLaki;
      case 'PEREMPUAN':
        return Gender.perempuan;
      default:
        return Gender.unknown;
    }
  }
}

/// Data pasien
class PatientInfoDTO {
  final String id;
  final String name;
  final Gender gender;
  final String address;
  final String phone;
  final bool siapMerencanakanKehamilan;
  final int rencanaDalamBerapaBulan;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PatientInfoDTO({
    required this.id,
    required this.name,
    required this.gender,
    required this.address,
    required this.phone,
    required this.siapMerencanakanKehamilan,
    required this.rencanaDalamBerapaBulan,
    required this.createdAt,
    required this.updatedAt,
  });

  PatientInfoDTO copyWith({
    String? id,
    String? name,
    Gender? gender,
    String? address,
    String? phone,
    bool? siapMerencanakanKehamilan,
    int? rencanaDalamBerapaBulan,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PatientInfoDTO(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      siapMerencanakanKehamilan:
          siapMerencanakanKehamilan ?? this.siapMerencanakanKehamilan,
      rencanaDalamBerapaBulan:
          rencanaDalamBerapaBulan ?? this.rencanaDalamBerapaBulan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory PatientInfoDTO.fromMap(Map<String, dynamic> map) {
    return PatientInfoDTO(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      gender: GenderX.fromApi(map['gender'] as String?),
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      siapMerencanakanKehamilan:
          map['siapMerencanakanKehamilan'] as bool? ?? false,
      rencanaDalamBerapaBulan:
          (map['rencanaDalamBerapaBulan'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  factory PatientInfoDTO.fromJson(String source) =>
      PatientInfoDTO.fromMap(json.decode(source) as Map<String, dynamic>);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'gender': gender.apiValue,
      'address': address,
      'phone': phone,
      'siapMerencanakanKehamilan': siapMerencanakanKehamilan,
      'rencanaDalamBerapaBulan': rencanaDalamBerapaBulan,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());
}

/// Wrapper respons API
class PatientInfoResponseDTO {
  final bool success;
  final String message;
  final PatientInfoDTO result;

  const PatientInfoResponseDTO({
    required this.success,
    required this.message,
    required this.result,
  });

  factory PatientInfoResponseDTO.fromMap(Map<String, dynamic> map) {
    return PatientInfoResponseDTO(
      success: map['success'] as bool? ?? false,
      message: map['message'] as String? ?? '',
      result: PatientInfoDTO.fromMap(map['result'] as Map<String, dynamic>),
    );
  }

  factory PatientInfoResponseDTO.fromJson(String source) =>
      PatientInfoResponseDTO.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );
}
