import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sewa_mobil_app/config/api_config.dart';
import 'package:sewa_mobil_app/models/booking_model.dart';
import 'package:sewa_mobil_app/services/auth_services.dart';

class BookingService {
  // Ambil daftar pemesanan (user: milik sendiri, admin: semua)
  static Future<List<BookingModel>> getBookings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> data = body['data']['bookings'] ?? [];
      return data.map((json) => BookingModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data pemesanan');
    }
  }

  // Ambil detail pemesanan
  static Future<BookingModel> getBookingById(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return BookingModel.fromJson(body['data']['booking']);
    } else {
      throw Exception(body['message'] ?? 'Pemesanan tidak ditemukan');
    }
  }

// Buat pemesanan baru
static Future<BookingModel> createBooking({
  required String carId,
  required DateTime startDate,
  required DateTime endDate,
  required String pickupLocation,
  required String returnLocation,
}) async {
  final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
  final headers = await AuthService.authHeaders();

  final response = await http.post(
    url,
    headers: headers,
    body: jsonEncode({
      'car': carId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
    }),
  );

  print('CREATE BOOKING RESPONSE: ${response.body}');  // ← Tambahkan debug

  final body = jsonDecode(response.body);

  // Tambahkan handling untuk status 200 juga
  if (response.statusCode == 201 || response.statusCode == 200) {
    if (body['data'] != null && body['data']['booking'] != null) {
      return BookingModel.fromJson(body['data']['booking']);
    } else if (body['data'] != null) {
      return BookingModel.fromJson(body['data']);
    } else {
      return BookingModel.fromJson(body);
    }
  } else {
    throw Exception(body['message'] ?? 'Gagal membuat pemesanan');
  }
}

// Batalkan pemesanan (User)
static Future<void> cancelBooking(String id, {String reason = "Dibatalkan oleh pengguna"}) async {
  print('=== CANCEL BOOKING ===');
  print('Booking ID: $id');
  print('Reason: $reason');
  
  if (id.isEmpty || id == 'null') {
    throw Exception('ID Booking tidak valid');
  }
  
  final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/cancel');
  final headers = await AuthService.authHeaders();
  
  // Coba beberapa opsi field name
  final response = await http.put(
    url,
    headers: headers,
    body: jsonEncode({
      'cancellationReason': reason, 
    }),
  );
  
  print('Response Status: ${response.statusCode}');
  print('Response Body: ${response.body}');
  
  if (response.statusCode == 200) {
    print('Cancel berhasil');
    return;
  } else {
    final body = jsonDecode(response.body);
    throw Exception(body['message'] ?? 'Gagal membatalkan pemesanan');
  }
}

  // Konfirmasi pemesanan (Admin)
  static Future<void> confirmBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/confirm');
    final headers = await AuthService.authHeaders();

    final response = await http.put(url, headers: headers);

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal konfirmasi pemesanan');
    }
  }

  // Selesaikan pemesanan (Admin)
  static Future<void> completeBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/complete');
    final headers = await AuthService.authHeaders();

    final response = await http.put(url, headers: headers);

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal menyelesaikan pemesanan');
    }
  }
}