class LoginRequestDTO {
  final String email;
  final String password;

  LoginRequestDTO({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

class UserInfo {
  final String id;
  final String email;
  final String name;
  final String role;

  UserInfo({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      role: json['role'],
    );
  }
}

class LoginResponseDTO {
  final String token;
  final UserInfo user;

  LoginResponseDTO({required this.token, required this.user});

  factory LoginResponseDTO.fromJson(Map<String, dynamic> json) {
    return LoginResponseDTO(
      token: json['result']['token'],
      user: UserInfo.fromJson(json['result']),
    );
  }
}
