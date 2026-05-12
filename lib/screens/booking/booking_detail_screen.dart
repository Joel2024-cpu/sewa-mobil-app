import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/models/booking_model.dart';
import 'package:sewa_mobil_app/services/booking_service.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';

class BookingDetailScreen extends StatefulWidget {
  final String bookingId;
  final String role;
  final VoidCallback? onUpdate;

  const BookingDetailScreen({super.key, required this.bookingId, required this.role, this.onUpdate});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  BookingModel? _booking;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final booking = await BookingService.getBookingById(widget.bookingId);
      if (mounted) setState(() {
        _booking = booking;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmBooking() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: const Text('Konfirmasi pesanan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.green), child: const Text('Konfirmasi')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await BookingService.confirmBooking(widget.bookingId);
        await _loadDetail();
        widget.onUpdate?.call();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan dikonfirmasi'), backgroundColor: Colors.green));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _completeBooking() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan Pesanan'),
        content: const Text('Mobil sudah dikembalikan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.green), child: const Text('Selesaikan')),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await BookingService.completeBooking(widget.bookingId);
        await _loadDetail();
        widget.onUpdate?.call();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan selesai'), backgroundColor: Colors.green));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

Future<void> _cancelBooking() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Batalkan Pesanan'),
      content: const Text('Batalkan pesanan ini?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
        TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Ya, Batalkan')),
      ],
    ),
  );
  
  if (confirm == true) {
    setState(() => _isLoading = true);
    try {
      await BookingService.cancelBooking(
        widget.bookingId,
        reason: "Dibatalkan oleh pengguna",  
      );
      await _loadDetail();
      widget.onUpdate?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan dibatalkan'), backgroundColor: Colors.orange),
        );
        Navigator.pop(context);  // Kembali ke halaman sebelumnya
      }
    } catch (e) {
      print('ERROR CANCEL: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _booking == null
              ? const Center(child: Text('Data tidak ditemukan'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: _booking!.statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                          child: Text(_booking!.statusText, style: TextStyle(color: _booking!.statusColor, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text('Informasi Mobil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: _booking!.carImage != null
                                    ? Image.network(_booking!.carImage!, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.directions_car))
                                    : Container(width: 80, height: 80, color: Colors.grey.shade200, child: const Icon(Icons.directions_car)),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_booking!.carName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text('Rp ${_formatPrice(_booking!.pricePerDay)}/hari', style: const TextStyle(fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Detail Sewa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildDetailRow('Tanggal Mulai', DateFormat('dd MMMM yyyy',).format(_booking!.startDate)),
                              const SizedBox(height: 8),
                              _buildDetailRow('Tanggal Selesai', DateFormat('dd MMMM yyyy',).format(_booking!.endDate)),
                              const SizedBox(height: 8),
                              _buildDetailRow('Lama Sewa', '${_booking!.totalDays} hari'),
                              const Divider(height: 24),
                              _buildDetailRow('Total Pembayaran', 'Rp ${_formatPrice(_booking!.totalPrice)}', isBold: true),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (widget.role == 'admin') ...[
                        if (_booking!.status == 'pending') _buildActionButton('Konfirmasi Pesanan', Icons.check_circle, Colors.green, _confirmBooking),
                        if (_booking!.status == 'confirmed') _buildActionButton('Selesaikan Pesanan', Icons.done_all, Colors.teal, _completeBooking),
                      ] else ...[
                        if (_booking!.status == 'pending') _buildActionButton('Batalkan Pesanan', Icons.cancel, Colors.red, _cancelBooking),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 16 : 14)),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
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