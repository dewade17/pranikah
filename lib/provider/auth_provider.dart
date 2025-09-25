import 'package:flutter/material.dart';
import 'package:pranikah/dto/login.dart';
import 'package:pranikah/dto/register.dart';
import 'package:pranikah/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService apiService = ApiService();
  bool isLoading = false;

  Future<bool> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      final request = LoginRequestDTO(email: email, password: password);

      final response = await apiService.login(request.toJson());

      final loginResponse = LoginResponseDTO.fromJson(response);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', loginResponse.token);
      await prefs.setString('role', loginResponse.user.role);
      await prefs.setString('userId', loginResponse.user.id);

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
  isLoading = true;
  notifyListeners();

  try {
    final request = RegisterRequestDTO(
      name: name,
      email: email,
      password: password,
    );

    final response = await apiService.register(request.toJson());
    final registerResponse = RegisterResponseDTO.fromJson(response);

    if (registerResponse.success) {
      return true; // ✅ Sukses register
    } else {
      print("❌ Gagal register: ${registerResponse.message}");
      return false;
    }
  } catch (e) {
    print("❌ Exception saat register: $e");
    return false;
  } finally {
    isLoading = false;
    notifyListeners();
  }
}

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('userId');
    notifyListeners();
  }

  Future<bool> isUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? role = prefs.getString('role');
    return role == "USER";
  }
}
