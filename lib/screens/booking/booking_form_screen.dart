import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sewa_mobil_app/models/car_model.dart';
import 'package:sewa_mobil_app/services/booking_service.dart';
import 'package:sewa_mobil_app/services/car_services.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';
import 'package:sewa_mobil_app/screens/payment/payment_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;

  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = false;
  bool _isChecking = false;
  bool _isAvailable = true;

  final DateFormat _dateFormat = DateFormat('dd MMMM yyyy');

  @override
  void initState() {
    super.initState();
    _checkAvailability();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
      await _checkAvailability();
    }
  }

  Future<void> _checkAvailability() async {
    setState(() => _isChecking = true);
    try {
      final available = await CarService.checkAvailability(
        widget.car.id!,
        _startDate,
        _endDate,
      );
      setState(() => _isAvailable = available);
    } catch (e) {
      print('Availability check error: $e');
      setState(() => _isAvailable = false);
    } finally {
      setState(() => _isChecking = false);
    }
  }

  int get _totalDays => _endDate.difference(_startDate).inDays + 1;
  double get _totalPrice => widget.car.pricePerDay * _totalDays;

  Future<void> _createBooking() async {
    if (!_isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mobil tidak tersedia pada tanggal tersebut'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // DEBUG: Cek data sebelum kirim
    print('=== MEMBUAT BOOKING ===');
    print('Car ID: ${widget.car.id}');
    print('Car Name: ${widget.car.name}');
    print('Start Date: $_startDate');
    print('End Date: $_endDate');
    print('Total Days: $_totalDays');
    print('Total Price: $_totalPrice');

    try {
      final booking = await BookingService.createBooking(
        carId: widget.car.id!,
        startDate: _startDate,
        endDate: _endDate,
        pickupLocation: 'Lokasi Pengambilan',
        returnLocation: 'Lokasi Pengembalian', 
      );

      print('BOOKING SUCCESS: ${booking.id}');
      print('Booking Status: ${booking.status}');

      if (mounted) {
        // Navigasi ke payment screen dengan data lengkap
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              booking: booking,
              car: widget.car,  
              totalPrice: _totalPrice,
              startDate: _startDate,
              endDate: _endDate,
            ),
          ),
        );
      }
    } catch (e) {
      print('BOOKING ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pemesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memproses pemesanan...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Mobil
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey.shade200,
                            ),
                            child: widget.car.images.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      widget.car.images.first,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.directions_car),
                                    ),
                                  )
                                : const Icon(Icons.directions_car),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.car.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${widget.car.brand} • ${widget.car.type.toUpperCase()}',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  'Rp ${_formatPrice(widget.car.pricePerDay)}/hari',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Pilih Tanggal Sewa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  _buildDateTile(
                    'Tanggal Mulai',
                    _startDate,
                    () => _selectDate(context, true),
                  ),
                  const SizedBox(height: 12),
                  _buildDateTile(
                    'Tanggal Selesai',
                    _endDate,
                    () => _selectDate(context, false),
                  ),
                  const SizedBox(height: 16),

                  if (_isChecking)
                    const Center(child: CircularProgressIndicator())
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _isAvailable
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _isAvailable ? Colors.green : Colors.red,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isAvailable ? Icons.check_circle : Icons.cancel,
                            color: _isAvailable ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _isAvailable
                                  ? 'Mobil tersedia untuk disewa'
                                  : 'Mobil tidak tersedia, silakan pilih tanggal lain',
                              style: TextStyle(
                                color: _isAvailable ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  const Text(
                    'Ringkasan Sewa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Lama Sewa', '$_totalDays hari'),
                  _buildSummaryRow(
                    'Harga per hari',
                    'Rp ${_formatPrice(widget.car.pricePerDay)}',
                  ),
                  const Divider(height: 24),
                  _buildSummaryRow(
                    'Total Pembayaran',
                    'Rp ${_formatPrice(_totalPrice)}',
                    isBold: true,
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: (_isAvailable && !_isLoading)
                        ? _createBooking
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDateTile(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Row(
              children: [
                Text(_dateFormat.format(date)),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: isBold ? const Color(0xFF1A1A2E) : null,
            ),
          ),
        ],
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
      if (count % 3 == 0 && i != 0) {
        result = '.$result';
      }
    }
    return result;
  }
}