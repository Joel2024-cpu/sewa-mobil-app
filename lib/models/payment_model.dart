import 'package:flutter/material.dart';

class PaymentModel {
  final String? id;
  final String bookingId;
  final double amount;
  final String method;
  final String status; // pending, paid, verified, failed, refunded
  final String? proofImage;
  final DateTime? createdAt;

  PaymentModel({
    this.id,
    required this.bookingId,
    required this.amount,
    required this.method,
    required this.status,
    this.proofImage,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] as String?,
      bookingId: json['booking']?['_id'] ?? json['bookingId'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: json['method'] as String? ?? 'bank_transfer',
      status: json['status'] as String? ?? 'pending',
      proofImage: json['proofImage'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Menunggu Verifikasi';
      case 'paid':
        return 'Sudah Dibayar';
      case 'verified':
        return 'Terverifikasi';
      case 'failed':
        return 'Gagal';
      case 'refunded':
        return 'Dikembalikan';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.blue;
      case 'verified':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}