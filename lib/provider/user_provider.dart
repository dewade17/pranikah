import 'package:flutter/material.dart';
import 'package:pranikah/dto/user.dart';
import 'package:pranikah/services/api_service.dart';


class UserProvider extends ChangeNotifier {
  final ApiService apiService = ApiService();
  bool isLoading = false;

  List<UserDTO> _items = [];

  Future<UserDTO> getUser(String userId) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.fetchData('user/$userId');
      isLoading = false;
      notifyListeners();
      return UserDTO.fromJson(response['result']);
    } catch (e) {
      isLoading = false;
      notifyListeners();
      throw Exception('Failed to fetch user data: $e');
    }
  }

  Future<UserDTO> updateUser(UserDTO user) async {
    if (user.id!.isEmpty) {
      throw ArgumentError('updateUser requires id');
    }
    isLoading = true;
    try {
      // Pilih salah satu: kalau backend kamu snake_case, pakai toUpdateJson(camel: false)
      final body = user.toUpdateJson(camel: false);

      final res = await apiService.updateData('user/${user.id}', body);

      final dto = UserDTO.fromJson(Map<String, dynamic>.from(res['result']));

      final i = _items.indexWhere((x) => x.id == dto.id);
      if (i >= 0) {
        _items[i] = dto;
      } else {
        _items = [..._items, dto];
      }
      notifyListeners();
      return dto;
    } finally {
      isLoading = false;
    }
  }

  Future<UserDTO> createUser(UserDTO user) async {
    isLoading = true;
    try {
      final body = user.toUpdateJson();
      final res = await apiService.postData('auth/register', body);
      final dto = UserDTO.fromJson(Map<String, dynamic>.from(res['result']));
      _items = [..._items, dto];
      notifyListeners();
      return dto;
    } finally {
      isLoading = false;
    }
  }
}
