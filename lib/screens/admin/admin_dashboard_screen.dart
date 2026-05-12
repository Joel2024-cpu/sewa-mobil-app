import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/services/admin_service.dart';
import 'package:sewa_mobil_app/services/car_services.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  int _totalCars = 0;
  int _totalUsers = 0;
  int _totalBookings = 0;
  int _totalRevenue = 0;
  int _pending = 0;
  int _confirmed = 0;
  int _ongoing = 0;
  int _completed = 0;
  int _cancelled = 0;
  List<dynamic> _recentBookings = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    try {
      final cars = await CarService.getCars();
      _totalCars = cars.length;

      _totalUsers = await AdminService.getTotalUsers();

      final bookings = await AdminService.getAllBookings();
      _totalBookings = bookings.length;

      _pending = bookings.where((b) => b['status'] == 'pending').length;
      _confirmed = bookings.where((b) => b['status'] == 'confirmed').length;
      _ongoing = bookings.where((b) => b['status'] == 'ongoing').length;
      _completed = bookings.where((b) => b['status'] == 'completed').length;
      _cancelled = bookings.where((b) => b['status'] == 'cancelled').length;

      int total = 0;
      for (var b in bookings) {
        if (b['status'] == 'completed') {
          total += (b['totalPrice'] ?? 0) as int;
        }
      }
      _totalRevenue = total;

      _recentBookings = bookings.reversed.take(5).toList();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int number) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(number);
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDashboard),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ========== 4 KARTU OVERVIEW ==========
                  Row(
                    children: [
                      Expanded(child: _cardInfo('Mobil', '$_totalCars', Icons.directions_car, Colors.blue)),
                      const SizedBox(width: 12),
                      Expanded(child: _cardInfo('User', '$_totalUsers', Icons.people, Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _cardInfo('Booking', '$_totalBookings', Icons.book_online, Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(child: _cardInfo('Pendapatan', _formatRupiah(_totalRevenue), Icons.money, Colors.teal)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ========== TITLE ==========
                  const Text(
                    'Status Pemesanan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // ========== 5 STATUS ==========
                  Row(
                    children: [
                      Expanded(child: _chipStatus('Menunggu', _pending, Colors.orange)),
                      const SizedBox(width: 8),
                      Expanded(child: _chipStatus('Dikonfirmasi', _confirmed, Colors.blue)),
                      const SizedBox(width: 8),
                      Expanded(child: _chipStatus('Berlangsung', _ongoing, Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _chipStatus('Selesai', _completed, Colors.teal)),
                      const SizedBox(width: 8),
                      Expanded(child: _chipStatus('Dibatalkan', _cancelled, Colors.red)),
                      const SizedBox(width: 8),
                      Expanded(child: Container()), // Spacer
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ========== PEMESANAN TERBARU ==========
                  const Text(
                    'Pemesanan Terbaru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (_recentBookings.isEmpty)
                    const Center(child: Text('Belum ada pemesanan', style: TextStyle(color: Colors.grey)))
                  else
                    Column(
                      children: _recentBookings.map((booking) {
                        return _cardBooking(booking);
                      }).toList(),
                    ),
                ],
              ),
            ),
    );
  }

  // Kartu Info (seragam)
  Widget _cardInfo(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  // Chip Status (seragam)
  Widget _chipStatus(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  // Kartu Booking
  Widget _cardBooking(dynamic booking) {
    final status = booking['status'];
    Color statusColor;
    String statusText;

    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Menunggu';
        break;
      case 'confirmed':
        statusColor = Colors.blue;
        statusText = 'Dikonfirmasi';
        break;
      case 'ongoing':
        statusColor = Colors.green;
        statusText = 'Berlangsung';
        break;
      case 'completed':
        statusColor = Colors.teal;
        statusText = 'Selesai';
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusText = 'Dibatalkan';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getIcon(status), color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking['car']?['name'] ?? 'Mobil',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(booking['createdAt'])} • ${booking['bookingCode']}',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              statusText,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: statusColor),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String status) {
    switch (status) {
      case 'pending': return Icons.pending;
      case 'confirmed': return Icons.check_circle;
      case 'ongoing': return Icons.directions_car;
      case 'completed': return Icons.done_all;
      case 'cancelled': return Icons.cancel;
      default: return Icons.book_online;
    }
  }
}