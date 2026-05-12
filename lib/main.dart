import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'services/auth_services.dart';
import 'screens/car/car_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sewa Mobil App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1A2E),
        ),
        primaryColor: const Color(0xFF1A1A2E),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
        ),
      ),
      home: FutureBuilder<bool>(
        future: AuthService.isLoggedIn(),
        builder: (context, snapshot) {
          // Sedang loading cek token
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF1A1A2E),
                ),
              ),
            );
          }
          
          // Jika sudah login, ke halaman daftar mobil
          if (snapshot.hasData && snapshot.data == true) {
            return const CarListScreen();
          }
          
          // Belum login, ke halaman login
          return const LoginScreen();
        },
      ),
    );
  }
}