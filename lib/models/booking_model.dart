import 'package:flutter/material.dart';

class BookingModel {
  final String? id;
  final String carId;
  final String carName;
  final String? carImage;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final double pricePerDay;
  final double totalPrice;
  final String status;
  final DateTime? createdAt;
  final Map<String, dynamic>? payment;
  final String? bookingCode;
  final String? paymentStatus;

  BookingModel({
    this.id,
    required this.carId,
    required this.carName,
    this.carImage,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.pricePerDay,
    required this.totalPrice,
    required this.status,
    this.createdAt,
    this.payment,
    this.bookingCode,
    this.paymentStatus,
  });

  /// Factory from JSON - AMAN dari error
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Handle data car yang mungkin nested atau flat
    Map<String, dynamic> carData = {};
    String tempCarId = '';
    String tempCarName = '';
    String? tempCarImage;

    // Cek apakah data car ada dalam bentuk object
    if (json['car'] != null && json['car'] is Map<String, dynamic>) {
      carData = json['car'] as Map<String, dynamic>;
      tempCarId = carData['_id'] ?? carData['id'] ?? '';
      tempCarName = carData['name'] ?? '';
      if (carData['images'] != null && 
          carData['images'] is List && 
          carData['images'].isNotEmpty) {
        tempCarImage = carData['images'][0].toString();
      }
    } else {
      // Fallback jika data car flat
      tempCarId = json['carId'] ?? json['car_id'] ?? '';
      tempCarName = json['carName'] ?? json['car_name'] ?? '';
      tempCarImage = json['carImage'] ?? json['car_image'];
    }

    // Parse dates dengan safety
    DateTime parseDate(dynamic dateStr) {
      if (dateStr == null) return DateTime.now();
      try {
        return DateTime.parse(dateStr.toString());
      } catch (e) {
        return DateTime.now();
      }
    }

    return BookingModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      carId: tempCarId,
      carName: tempCarName,
      carImage: tempCarImage,
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      // PERBAIKAN: Tambahkan 'duration' karena API pakai duration
      totalDays: (json['duration'] ?? json['totalDays'] ?? json['total_days'] ?? 0).toInt(),
      pricePerDay: (json['pricePerDay'] ?? json['price_per_day'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? json['total_price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null ? parseDate(json['createdAt']) : null,
      payment: json['payment'] as Map<String, dynamic>?,
      bookingCode: json['bookingCode'],
      paymentStatus: json['paymentStatus'],
    );
  }

  /// To JSON untuk request
  Map<String, dynamic> toJson() {
    return {
      'carId': carId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }

  /// Warna status
  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return Colors.teal;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Teks status dalam Bahasa Indonesia
  String get statusText {
    switch (status) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'ongoing':
        return 'Sedang Berlangsung';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  /// Copy with method (opsional)
  BookingModel copyWith({
    String? id,
    String? carId,
    String? carName,
    String? carImage,
    DateTime? startDate,
    DateTime? endDate,
    int? totalDays,
    double? pricePerDay,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
    Map<String, dynamic>? payment,
    String? bookingCode,
    String? paymentStatus,
  }) {
    return BookingModel(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      carName: carName ?? this.carName,
      carImage: carImage ?? this.carImage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      payment: payment ?? this.payment,
      bookingCode: bookingCode ?? this.bookingCode,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }
}