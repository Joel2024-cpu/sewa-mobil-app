import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sewa_mobil_app/config/api_config.dart';
import 'package:sewa_mobil_app/models/car_model.dart';
import 'package:sewa_mobil_app/services/auth_services.dart';

class CarService {
  // Ambil semua mobil dengan filter (public)
  static Future<List<CarModel>> getCars({
    String? search,
    String? type,
    String? brand,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;

    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}')
        .replace(queryParameters: queryParams);

    final response = await http.get(url);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> data = body['data']['cars'] ?? [];
      return data.map((json) => CarModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data mobil');
    }
  }

  // Ambil detail mobil
  static Future<CarModel> getCarById(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final response = await http.get(url);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception(body['message'] ?? 'Mobil tidak ditemukan');
    }
  }

  // Cek ketersediaan mobil
  static Future<bool> checkAvailability(
    String carId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$carId/availability'
      '?startDate=${startDate.toIso8601String()}'
      '&endDate=${endDate.toIso8601String()}',
    );

    final response = await http.get(url);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return body['data']['isAvailable'] ?? false;
    }
    return false;
  }

  // CREATE mobil (Admin only)
  static Future<CarModel> createCar(CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}');
    final headers = await AuthService.authHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(car.toJson()),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception(body['message'] ?? 'Gagal menambahkan mobil');
    }
  }

  // UPDATE mobil (Admin only)
  static Future<CarModel> updateCar(String id, CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await AuthService.authHeaders();

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(car.toJson()),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car']);
    } else {
      throw Exception(body['message'] ?? 'Gagal update mobil');
    }
  }

  // DELETE mobil (Admin only)
  static Future<void> deleteCar(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await AuthService.authHeaders();

    final response = await http.delete(url, headers: headers);

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal hapus mobil');
    }
  }
}
