import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sewa_mobil_app/config/api_config.dart';
import 'package:sewa_mobil_app/models/payment_model.dart';
import 'package:sewa_mobil_app/services/auth_services.dart';

class PaymentService {
  // Ambil riwayat pembayaran
  static Future<List<PaymentModel>> getPayments() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await AuthService.authHeaders();

    final response = await http.get(url, headers: headers);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> data = body['data']['payments'] ?? [];
      return data.map((json) => PaymentModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data pembayaran');
    }
  }

  // Buat pembayaran
  static Future<PaymentModel> createPayment({
    required String bookingId,
    required double amount,
    required String method,
    String? proofImage,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final headers = await AuthService.authHeaders();

    // Konversi method dari Flutter ke API
    String apiMethod = method;
    if (method == 'transfer_bank') {
      apiMethod = 'transfer_bank';
    } else if (method == 'credit_card') {
      apiMethod = 'credit_card';
    } else if (method == 'cash') {
      apiMethod = 'cash';
    }

    print('=== CREATE PAYMENT ===');
    print('Booking ID: $bookingId');
    print('Amount: $amount');
    print('Method (asli): $method');
    print('Method (API): $apiMethod');

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'bookingId': bookingId, 
        'amount': amount,
        'method': apiMethod, 
        if (proofImage != null) 'proofImage': proofImage,
      }),
    );

    print('Payment Response Status: ${response.statusCode}');
    print('Payment Response Body: ${response.body}');

    final responseBody = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      if (responseBody['data'] != null &&
          responseBody['data']['payment'] != null) {
        return PaymentModel.fromJson(responseBody['data']['payment']);
      } else if (responseBody['data'] != null) {
        return PaymentModel.fromJson(responseBody['data']);
      } else {
        return PaymentModel.fromJson(responseBody);
      }
    } else {
      throw Exception(responseBody['message'] ?? 'Gagal membuat pembayaran');
    }
  }

 // Verifikasi pembayaran (Admin)
static Future<void> verifyPayment(String id) async {
  print('=== VERIFY PAYMENT ===');
  print('Payment ID: $id');
  
  if (id.isEmpty || id == 'null') {
    throw Exception('Payment ID tidak valid');
  }
  
  final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/verify');
  final headers = await AuthService.authHeaders();
  
  print('URL: $url');
  
  final response = await http.put(
    url,
    headers: headers,
    body: jsonEncode({
      'status': 'success',  
    }),
  );
  
  print('Verify Response Status: ${response.statusCode}');
  print('Verify Response Body: ${response.body}');
  
  if (response.statusCode == 200) {
    print('Verifikasi berhasil');
    return;
  } else {
    final body = jsonDecode(response.body);
    throw Exception(body['message'] ?? 'Gagal verifikasi pembayaran');
  }
}
}
