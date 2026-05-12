import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/models/booking_model.dart';
import 'package:sewa_mobil_app/services/booking_service.dart';
import 'package:sewa_mobil_app/services/auth_services.dart'; 
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';
import 'package:sewa_mobil_app/screens/booking/booking_detail_screen.dart';
import 'package:sewa_mobil_app/screens/car/car_list_screen.dart'; 

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  String _role = 'user';
  String _selectedStatus = 'semua';

  final List<String> _statusFilters = ['semua', 'pending', 'confirmed', 'ongoing', 'completed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final role = await AuthService.getRole();
      final bookings = await BookingService.getBookings();
      if (mounted) setState(() {
        _role = role ?? 'user';
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<BookingModel> get _filteredBookings {
    if (_selectedStatus == 'semua') return _bookings;
    return _bookings.where((b) => b.status == _selectedStatus).toList();
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'semua': return 'Semua';
      case 'pending': return 'Menunggu';
      case 'confirmed': return 'Dikonfirmasi';
      case 'ongoing': return 'Berlangsung';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      default: return status;
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_role == 'admin' ? 'Kelola Pemesanan' : 'Pemesanan Saya'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Kembali ke halaman daftar mobil
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const CarListScreen()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memuat pemesanan...')
          : Column(
              children: [
                // Filter Status
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statusFilters.map((status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_getStatusText(status)),
                          selected: _selectedStatus == status,
                          onSelected: (selected) => setState(() => _selectedStatus = selected ? status : 'semua'),
                          backgroundColor: Colors.grey.shade200,
                          selectedColor: const Color(0xFF1A1A2E).withOpacity(0.2),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
                // List Pemesanan
                Expanded(
                  child: _filteredBookings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.book_online, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text('Belum ada pemesanan', style: TextStyle(color: Colors.grey.shade600)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredBookings.length,
                          itemBuilder: (context, index) {
                            final booking = _filteredBookings[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: booking.carImage != null
                                      ? Image.network(
                                          booking.carImage!,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.directions_car),
                                        )
                                      : Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey.shade200,
                                          child: const Icon(Icons.directions_car),
                                        ),
                                ),
                                title: Text(
                                  booking.carName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      '${DateFormat('dd/MM/yyyy').format(booking.startDate)} - ${DateFormat('dd/MM/yyyy').format(booking.endDate)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      'Total: Rp ${_formatPrice(booking.totalPrice)}',
                                      style: const TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: booking.statusColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    booking.statusText,
                                    style: TextStyle(
                                      color: booking.statusColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookingDetailScreen(
                                        bookingId: booking.id!,
                                        role: _role,
                                        onUpdate: _loadData,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}