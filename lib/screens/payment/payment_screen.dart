import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/models/booking_model.dart';
import 'package:sewa_mobil_app/models/car_model.dart';
import 'package:sewa_mobil_app/services/payment_service.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';
import 'package:sewa_mobil_app/screens/booking/booking_list_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;
  final CarModel car;
  final double totalPrice;
  final DateTime startDate;
  final DateTime endDate;

  const PaymentScreen({super.key, required this.booking, required this.car, required this.totalPrice, required this.startDate, required this.endDate});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'bank_transfer';
  bool _isLoading = false;
  final TextEditingController _proofController = TextEditingController();

  final List<Map<String, dynamic>> _paymentMethods = [
    {'value': 'transfer_bank', 'label': 'Transfer Bank', 'icon': Icons.account_balance},
  ];

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);
    try {
      await PaymentService.createPayment(
        bookingId: widget.booking.id!,
        amount: widget.totalPrice,
        method: _selectedMethod,
        proofImage: _proofController.text.isEmpty ? null : _proofController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_selectedMethod == 'cash' ? 'Pesanan berhasil' : 'Menunggu verifikasi admin'), backgroundColor: Colors.green),
        );
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const BookingListScreen()), (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran'), backgroundColor: const Color(0xFF1A1A2E), foregroundColor: Colors.white),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memproses pembayaran...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Detail Pemesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Mobil', widget.car.name),
                          _buildInfoRow('Tanggal Sewa', '${DateFormat('dd/MM/yyyy').format(widget.startDate)} - ${DateFormat('dd/MM/yyyy').format(widget.endDate)}'),
                          _buildInfoRow('Total', 'Rp ${_formatPrice(widget.totalPrice)}', isBold: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._paymentMethods.map((method) => RadioListTile<String>(
                        value: method['value'].toString(),
                        groupValue: _selectedMethod,
                        onChanged: (value) => setState(() => _selectedMethod = value ?? _selectedMethod),
                        title: Text(method['label']),
                        contentPadding: EdgeInsets.zero,
                      )),
                  if (_selectedMethod == 'bank_transfer') ...[
                    const SizedBox(height: 16),
                    const Text('Bukti Transfer (URL)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _proofController,
                      decoration: InputDecoration(hintText: 'URL gambar bukti transfer', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Rekening Tujuan:', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('Bank BCA', style: TextStyle(color: Colors.blue)),
                          Text('123-456-7890'),
                          Text('a.n. PT Sewa Mobil Indonesia'),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Bayar Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ]),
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