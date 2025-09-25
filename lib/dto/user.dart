// HAPUS: import 'dart:ffi';
class UserDTO {
  final String? id;
  final String email;
  final String name;
  final String password;
  final String role;

  UserDTO({
    this.id,
    required this.email,
    required this.name,
    required this.password,
    required this.role,
  });

  factory UserDTO.register({
    required String email,
    required String name,
    required String password,
    required String role,
    int? age,
    String? gender,
    double? weight,
    double? height,
    int? pressure,
  }) {
    return UserDTO(
      email: email,
      name: name,
      password: password,
      role: role,
    );
  }

  factory UserDTO.fromJson(Map<String, dynamic> json) {
    return UserDTO(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      password: json['password'] as String? ?? '',
      role: json['role'] as String? ?? '',

    );
  }

  UserDTO copyWith({
    String? id,
    String? email,
    String? name,
    String? password,
    String? role,
    int? age,
    String? gender,
    double? weight,
    double? height,
    int? pressure,
  }) {
    return UserDTO(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      password: password ?? this.password,
      role: role ?? this.role,
    );
  }

  /// Default: snake_case (sering dipakai di backend kamu)
  Map<String, dynamic> toJsonSnake() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'password': password,
      'role': role,
    };
  }

  /// Alternatif: camelCase
  Map<String, dynamic> toJsonCamel() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'password': password,
      'role': role,
    };
  }

  /// Untuk update: kirim hanya field yang terisi (tidak null/tidak kosong)
  Map<String, dynamic> toUpdateJson({bool camel = false}) {
    final src = camel ? toJsonCamel() : toJsonSnake();
    final out = <String, dynamic>{};
    src.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.isEmpty) return;
      out[k] = v;
    });
    return out;
  }
}

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.round();
  if (v is String) return int.tryParse(v);
  return null;
}

double? _asDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
