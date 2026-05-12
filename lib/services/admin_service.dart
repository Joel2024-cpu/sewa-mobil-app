import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sewa_mobil_app/config/api_config.dart';
import 'package:sewa_mobil_app/services/auth_services.dart';

class AdminService {
  // Ambil statistik dashboard
  static Future<Map<String, dynamic>> getStats() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.usersPrefix}/stats');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    print('STATS RESPONSE: ${response.body}');

    if (response.statusCode == 200) {
      return body['data'] ?? {};
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil statistik');
    }
  }

  // Ambil semua user (untuk total user)
  static Future<int> getTotalUsers() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.usersPrefix}');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> users = body['data']['users'] ?? [];
      return users.length;
    } else {
      return 0;
    }
  }

  // Ambil semua pemesanan
  static Future<List<dynamic>> getAllBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return body['data']['bookings'] ?? [];
    } else {
      return [];
    }
  }
}