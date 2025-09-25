class RegisterRequestDTO {
  final String name;
  final String email;
  final String password;

  RegisterRequestDTO({
    required this.name,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
  };
}

class RegisterResponseDTO {
  final bool success;
  final String message;

  RegisterResponseDTO({required this.success, required this.message});

  factory RegisterResponseDTO.fromJson(Map<String, dynamic> json) {
    return RegisterResponseDTO(success: json['success'], message: json['message']);
  }
}
