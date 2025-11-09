import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:kos_hunter/screen/tambah_booking_user_screen.dart';

class LihatDetailScreen extends StatefulWidget {
  final int kosId;
  final String token;
  final Map<String, dynamic> userData; // ✅ Tambahkan parameter userData

  const LihatDetailScreen({
    super.key,
    required this.kosId,
    required this.token,
    required this.userData, // ✅ Tambahkan required userData
  });

  @override
  State<LihatDetailScreen> createState() => _LihatDetailScreenState();
}

class _LihatDetailScreenState extends State<LihatDetailScreen> {
  Map<String, dynamic>? kosData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchKosDetail();
  }

  Future<void> fetchKosDetail() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/kos/${widget.kosId}");
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          kosData = jsonDecode(response.body)['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memuat data kos!',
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
            'Terjadi kesalahan koneksi ke server.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F41BB),
        title: Text(
          "Detail Kos",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : kosData == null
              ? Center(
                  child: Text("Data tidak ditemukan",
                      style: GoogleFonts.poppins()),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          kosData!['image'] ??
                              "https://via.placeholder.com/400x250.png?text=No+Image",
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        kosData!['name'] ?? "Nama Kos",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F41BB),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kosData!['address'] ?? "Alamat tidak tersedia",
                        style: GoogleFonts.poppins(fontSize: 15),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Icon(Icons.price_change, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Text(
                            "Rp ${kosData!['price']}/bulan",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Deskripsi",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kosData!['description'] ??
                            "Tidak ada deskripsi untuk kos ini.",
                        style: GoogleFonts.poppins(fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingPage(
                                  kosId: kosData!['id'],
                                  token: widget.token,
                                  kosName: kosData!['name'] ?? '',
                                  kosPrice: kosData!['price'].toString(),
                                  kosImage: kosData!['image'] ??
                                      'https://via.placeholder.com/400x250.png?text=No+Image',
                                  fasilitas: kosData!['facilities'] ?? [],
                                  userData: widget.userData, // ✅ Tambahkan ini
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F41BB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Booking Sekarang",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
