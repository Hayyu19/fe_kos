import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:kos_hunter/screen/data_booking_admin_screen.dart';
import 'package:kos_hunter/screen/profil_admin_screen.dart';
import 'package:kos_hunter/screen/tambah_kos_screen.dart';
import 'package:kos_hunter/screen/update_kos_screen.dart';

// ✅ Ganti nama package dari fe_kos ke kos_hunter

class HomeAdmin extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const HomeAdmin({
    super.key,
    required this.userData,
    required this.token,
  });

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  int selectedIndex = 0;
  List<dynamic> kosList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchKosData();
  }

  Future<void> fetchKosData() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/kos");

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final currentUserId = widget.userData['id'];
        final allKos = data['data'] as List;

        final filteredKos = allKos.where((kos) {
          final ownerId = kos['owner_id'] ?? kos['user_id'] ?? kos['admin_id'];
          return ownerId == currentUserId;
        }).toList();

        setState(() {
          kosList = filteredKos;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Gagal memuat data kos (${response.statusCode})",
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Tidak dapat terhubung ke server Laravel!",
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.userData;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Image.asset('assets/images/logokos.png', width: 30),
              const SizedBox(width: 8),
              Text(
                "PapiKos Admin",
                style: GoogleFonts.poppins(
                  color: const Color(0xFF1F41BB),
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        "Hai, ${user['name'] ?? 'Admin'} 👋",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Kelola kos kamu di sini",
                        style: GoogleFonts.poppins(color: Colors.black54),
                      ),
                      const SizedBox(height: 20),

                      // Judul Daftar Kos
                      Text(
                        "Daftar Kos Kamu",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // List Kos
                      Column(
                        children: kosList.isEmpty
                            ? [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 50),
                                  child: Text(
                                    "Belum ada kos yang kamu tambahkan 😅",
                                    style: GoogleFonts.poppins(
                                      color: Colors.black54,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ]
                            : kosList.map((kos) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 15),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 5,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Gambar Kos
                                      ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(15),
                                          bottomLeft: Radius.circular(15),
                                        ),
                                        child: Image.network(
                                          (kos['images'] != null &&
                                                  kos['images'].isNotEmpty)
                                              ? kos['images'][0]['url']
                                              : "https://via.placeholder.com/120x100.png?text=No+Image",
                                          width: 120,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      ),

                                      // Detail Kos
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                kos['name'] ?? "Nama Kos",
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                "Rp ${kos['price']}/bulan",
                                                style: GoogleFonts.poppins(
                                                  color:
                                                      const Color(0xFF1F41BB),
                                                ),
                                              ),
                                              Text(
                                                kos['address'] ??
                                                    "Alamat tidak tersedia",
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              Text(
                                                "Gender: ${kos['gender'] ?? '-'}",
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: Colors.black87,
                                                ),
                                              ),

                                              // Tombol Update
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: TextButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            UpdateKosScreen(
                                                          kosId: kos['id'],
                                                          token: widget.token,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Text(
                                                    "Update Kos",
                                                    style: GoogleFonts.poppins(
                                                      color: const Color(
                                                          0xFF1F41BB),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

        // Bottom Navigation Bar
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,
          backgroundColor: const Color(0xFF1F41BB),
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() => selectedIndex = index);

            // Arahkan ke halaman sesuai index
            if (index == 0) {
            } else if (index == 1) {
              // Tambah Kos
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => TambahKosScreen(token: widget.token),
                ),
              );
            } else if (index == 2) {
              // Data Booking
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => DataBookingScreen(token: widget.token),
                ),
              );
            } else if (index == 3) {
              // Profil Admin
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => HomeAdmin(
                    token: widget.token,
                    userData: {'name': 'Guest'}, // <- ini harus dikirim
                  ),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Beranda",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_box),
              label: "Tambah Kos",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: "Data Booking",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profil",
            ),
          ],
        ));
  }
}
