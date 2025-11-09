import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kos_hunter/screen/welcome_screen.dart'; // pastikan file ini ada

class ProfilPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String token; // ✅ konsisten dengan pemanggilan dari HomeUser

  const ProfilPage({
    super.key,
    required this.userData,
    required this.token,
  });

  // ✅ Fungsi Logout (bisa ditambahkan SharedPreferences nanti)
  void _logout(BuildContext context) async {
    // Jika kamu pakai SharedPreferences untuk menyimpan token, aktifkan kode ini:
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.clear();

    // Navigasi kembali ke WelcomeScreen dan hapus semua halaman sebelumnya
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Profil",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ✅ Foto profil atau inisial user
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey.shade300,
              child: Text(
                (userData['name'] != null && userData['name'].isNotEmpty)
                    ? userData['name'][0].toUpperCase()
                    : "U",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ✅ Nama
            Text(
              userData['name'] ?? "User",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 4),

            // ✅ Nomor telepon
            Text(
              userData['phone'] ?? "+62 812-xxxx-xxxx",
              style: GoogleFonts.poppins(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

            // ✅ Tombol histori (bisa dikembangkan nanti)
            ElevatedButton(
              onPressed: () {
                // TODO: Navigasi ke halaman histori
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE6E8FF),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Center(
                  child: Text(
                    "Histori",
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ✅ Tombol logout
            GestureDetector(
              onTap: () => _logout(context),
              child: Text(
                "Log Out",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
