import 'package:flutter/material.dart';
import 'package:sewa_mobil_app/models/car_model.dart';
import 'package:sewa_mobil_app/services/car_services.dart';
import 'package:sewa_mobil_app/services/auth_services.dart';
import 'package:sewa_mobil_app/widgets/car_card.dart';
import 'package:sewa_mobil_app/widgets/loading_indicator.dart';
import 'package:sewa_mobil_app/screens/car/car_form_screen.dart';
import 'package:sewa_mobil_app/screens/booking/booking_form_screen.dart';
import 'package:sewa_mobil_app/screens/auth/login_screen.dart';
import 'package:sewa_mobil_app/screens/admin/admin_booking_screen.dart';
import 'package:sewa_mobil_app/screens/admin/admin_payment_screen.dart';
import 'package:sewa_mobil_app/screens/admin/admin_dashboard_screen.dart';  
import 'package:sewa_mobil_app/screens/booking/booking_list_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _role = 'user';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final role = await AuthService.getRole();
      final cars = await CarService.getCars(search: _searchQuery.isEmpty ? null : _searchQuery);

      if (mounted) {
        setState(() {
          _role = role ?? 'user';
          _cars = cars;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  void _onSearch(String query) {
    setState(() => _searchQuery = query);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_role == 'admin' ? 'Kelola Mobil' : 'Sewa Mobil'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          // ========== TOMBOL PEMESANAN SAYA (UNTUK USER) ==========
          if (_role == 'user')
            IconButton(
              icon: const Icon(Icons.book_online),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BookingListScreen()),
                );
              },
              tooltip: 'Pemesanan Saya',
            ),

          // ========== MENU ADMIN (HANYA UNTUK ROLE ADMIN) ==========
          if (_role == 'admin')
            PopupMenuButton<String>(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Menu Admin',
              onSelected: (value) {
                if (value == 'dashboard') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminDashboardScreen(),
                    ),
                  );
                } else if (value == 'verify_booking') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminBookingScreen(),
                    ),
                  );
                } else if (value == 'verify_payment') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminPaymentScreen(),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'dashboard',
                  child: Row(
                    children: [
                      Icon(Icons.dashboard, size: 20, color: Color(0xFF1A1A2E)),
                      SizedBox(width: 12),
                      Text('Dashboard'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'verify_booking',
                  child: Row(
                    children: [
                      Icon(Icons.book_online, size: 20, color: Color(0xFF1A1A2E)),
                      SizedBox(width: 12),
                      Text('Verifikasi Pemesanan'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'verify_payment',
                  child: Row(
                    children: [
                      Icon(Icons.payment, size: 20, color: Color(0xFF1A1A2E)),
                      SizedBox(width: 12),
                      Text('Verifikasi Pembayaran'),
                    ],
                  ),
                ),
              ],
            ),
          
          // ========== TOMBOL REFRESH ==========
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
          
          // ========== TOMBOL LOGOUT ==========
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari mobil...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _onSearch(''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              onChanged: _onSearch,
            ),
          ),
          // List Mobil
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: 'Memuat data mobil...')
                : _cars.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.directions_car,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'Mobil tidak ditemukan'
                                  : 'Belum ada data mobil',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                            if (_searchQuery.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearch('');
                                },
                                child: const Text('Hapus pencarian'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _cars.length,
                        itemBuilder: (context, index) {
                          final car = _cars[index];
                          return CarCard(
                            car: car,
                            onRent: _role == 'user' && car.isAvailable
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            BookingFormScreen(car: car),
                                      ),
                                    );
                                  }
                                : null,
                            onEdit: _role == 'admin'
                                ? () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            CarFormScreen(car: car),
                                      ),
                                    );
                                    if (result == true) _loadData();
                                  }
                                : null,
                            onDelete: _role == 'admin'
                                ? () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Hapus Mobil'),
                                        content: Text('Hapus ${car.name}?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Batal'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.red,
                                            ),
                                            child: const Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      try {
                                        await CarService.deleteCar(car.id!);
                                        _loadData();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Mobil dihapus'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(e.toString()),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: _role == 'admin'
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CarFormScreen(),
                  ),
                );
                if (result == true) _loadData();
              },
              backgroundColor: const Color(0xFF1A1A2E),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}