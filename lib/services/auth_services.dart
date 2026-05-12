import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sewa_mobil_app/config/api_config.dart';
import 'package:sewa_mobil_app/models/user_model.dart';

class AuthService {
  static const String _accessTokenKey = 'accessToken';
  static const String _refreshTokenKey = 'refreshToken';
  static const String _userKey = 'userData';

  // Simpan token setelah login/register
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    UserModel? user,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
    if (user != null) {
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    }
  }

  // Ambil access token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  // Ambil data user yang login
  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString != null) {
      return UserModel.fromJson(jsonDecode(userString));
    }
    return null;
  }

  // Ambil role user
  static Future<String?> getRole() async {
    final user = await getCurrentUser();
    return user?.role ?? 'user';
  }

  // Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Header untuk request yang memerlukan autentikasi
  static Future<Map<String, String>> authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // REGISTER
  static Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      }),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 201) {
      final data = body['data'];
      final user = UserModel.fromJson(data['user']);
      await saveTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
        user: user,
      );
      return user;
    } else {
      throw Exception(body['message'] ?? 'Registrasi gagal');
    }
  }

  // LOGIN
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final user = UserModel.fromJson(data['user']);
      await saveTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
        user: user,
      );
      return user;
    } else {
      throw Exception(body['message'] ?? 'Login gagal');
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authPrefix}/logout');
      final headers = await authHeaders();
      await http.post(url, headers: headers);
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
  }
}