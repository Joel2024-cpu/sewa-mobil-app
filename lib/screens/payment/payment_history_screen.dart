import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/services/payment_service.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  List<dynamic> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    try {
      final payments = await PaymentService.getPayments();
      if (mounted) setState(() {
        _payments = payments;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pembayaran'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPayments)],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memuat riwayat...')
          : _payments.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Belum ada riwayat pembayaran', style: TextStyle(color: Colors.grey.shade600)),
                ]))
              : ListView.builder(
                  itemCount: _payments.length,
                  itemBuilder: (context, index) {
                    final payment = _payments[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: payment.statusColor.withOpacity(0.2),
                          child: Icon(Icons.payment, color: payment.statusColor),
                        ),
                        title: Text('Rp ${_formatPrice(payment.amount)}'),
                        subtitle: Text('${DateFormat('dd/MM/yyyy').format(payment.createdAt ?? DateTime.now())} • ${payment.method}'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: payment.statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                          child: Text(payment.statusText, style: TextStyle(color: payment.statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  String _formatPrice(double price) {
    String priceStr = price.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = priceStr.length - 1; i >= 0; i--) {
      count++;
      result = priceStr[i] + result;
      if (count % 3 == 0 && i != 0) result = '.$result';
    }
    return result;
  }
}