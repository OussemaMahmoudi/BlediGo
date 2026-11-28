import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../models/user_model.dart';
import 'token_storage.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  final ApiClient _apiClient = ApiClient();

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  String? get role => _user?.role;

  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    final token = await TokenStorage.getToken();
    if (token != null) {
      try {
        final response = await _apiClient.dio.get(Endpoints.me);
        _user = UserModel.fromJson(response.data);
      } catch (e) {
        await TokenStorage.clear();
        _user = null;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<UserModel> login(String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post(Endpoints.login, data: {
        'email': email,
        'password': password,
        'role': role,
      });

      final token = response.data['token'];
      if (token != null) {
        await TokenStorage.saveToken(token);
        _user = UserModel.fromJson(response.data['user']);
        notifyListeners();
        return _user!;
      }
      throw Exception('Token not found in response');
    } catch (e) {
      String message = 'Login failed';
      if (e is DioException && e.response?.data != null) {
        message = e.response?.data['message'] ?? message;
      }
      throw Exception(message);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await TokenStorage.clear();
    _user = null;
    notifyListeners();
  }
}
