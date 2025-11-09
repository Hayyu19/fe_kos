import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kos_hunter/screen/data_booking_admin_screen.dart';
import 'package:kos_hunter/screen/home_admin_screen.dart';
import 'package:kos_hunter/screen/home_user_screen.dart';
import 'package:kos_hunter/screen/login_screen.dart';
import 'package:kos_hunter/screen/profil_admin_screen.dart';
import 'package:kos_hunter/screen/register_screen.dart';
import 'package:kos_hunter/screen/splash_screen.dart';
import 'package:kos_hunter/screen/tambah_kos_screen.dart';
import 'package:kos_hunter/screen/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PapiKos',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // ✅ perbaikan di sini
        // '/homeUser': (context) => const HomeUser(token: 'dummy_token'),
        // '/homeAdmin': (context) => const HomeAdmin(),
        // '/profilAdmin': (context) => const ProfilAdminPage(),
        // '/tambahKos': (context) => const TambahKosScreen(),

        '/dataBooking': (context) => const DataBookingScreen(token: 'isi_token_kamu'),
      },
    );
  }
}
