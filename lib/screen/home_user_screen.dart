import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:kos_hunter/screen/lihat_detail_screen.dart';
import 'package:kos_hunter/screen/profil_user.dart';
import 'package:kos_hunter/screen/status_user.dart';

class HomeUser extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const HomeUser({
    super.key,
    required this.userData,
    required this.token,
  });

  @override
  State<HomeUser> createState() => _HomeUserState();
}

class _HomeUserState extends State<HomeUser> {
  int selectedIndex = 0;
  String selectedGender = "Semua";
  String searchQuery = "";
  RangeValues selectedPriceRange = const RangeValues(400000, 700000);

  List<dynamic> kosList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchKosData();
  }

  Future<void> fetchKosData() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/owner/kos");

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          kosList = data['data'] ?? data;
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

  void _onItemTapped(int index) {
    setState(() => selectedIndex = index);

    if (index == 1) {
      // 🔹 Halaman Status Booking
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => StatusPage(
            bookings: const [], // ✅ placeholder kosong
            userData: widget.userData,
            token: widget.token,
          ),
        ),
      );
    } else if (index == 2) {
      // 🔹 Halaman Profil User
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilPage(
            token: widget.token,
            userData: widget.userData,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.userData;

    final filteredKos = kosList.where((kos) {
      final cocokGender = selectedGender == "Semua" ||
          (kos['gender']?.toString().toLowerCase() ==
              selectedGender.toLowerCase());
      final cocokCari = (kos['name'] ?? "")
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase().trim());
      final harga = double.tryParse(kos['price'].toString()) ?? 0;
      final cocokHarga =
          harga >= selectedPriceRange.start && harga <= selectedPriceRange.end;

      return cocokGender && cocokCari && cocokHarga;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F41BB)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset('assets/images/logokos.png', width: 30),
            const SizedBox(width: 8),
            Text(
              "PapiKos",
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
                    Text(
                      "Hai, ${user['name'] ?? 'User'} 👋",
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Temukan kos terbaik untukmu!",
                      style: GoogleFonts.poppins(color: Colors.black54),
                    ),
                    const SizedBox(height: 20),

                    // 🔹 Search Bar
                    TextField(
                      onChanged: (value) => setState(() => searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Cari kos impianmu',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: const Color(0xFFF5F6FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 🔹 Filter Gender
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Filter berdasarkan gender:",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        DropdownButton<String>(
                          value: selectedGender,
                          items: const [
                            DropdownMenuItem(
                              value: "Semua",
                              child: Text("Semua"),
                            ),
                            DropdownMenuItem(
                              value: "Putra",
                              child: Text("Putra"),
                            ),
                            DropdownMenuItem(
                              value: "Putri",
                              child: Text("Putri"),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => selectedGender = value!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 🔹 Filter Harga
                    Text(
                      "Filter berdasarkan harga:",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    RangeSlider(
                      values: selectedPriceRange,
                      min: 400000,
                      max: 700000,
                      divisions: 6,
                      labels: RangeLabels(
                        "Rp ${selectedPriceRange.start.toInt()}",
                        "Rp ${selectedPriceRange.end.toInt()}",
                      ),
                      onChanged: (values) =>
                          setState(() => selectedPriceRange = values),
                      activeColor: const Color(0xFF1F41BB),
                      inactiveColor: Colors.grey[300],
                    ),

                    const SizedBox(height: 15),
                    Text(
                      "Rekomendasi",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 🔹 Daftar Kos
                    Column(
                      children: filteredKos.isEmpty
                          ? [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 50),
                                child: Text(
                                  "Kos tidak ditemukan 😢",
                                  style: GoogleFonts.poppins(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ]
                          : filteredKos.map((kos) {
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
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(15),
                                        bottomLeft: Radius.circular(15),
                                      ),
                                      child: Image.network(
                                        kos['image'] ??
                                            "https://via.placeholder.com/120x100.png?text=No+Image",
                                        width: 120,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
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
                                                color: const Color(0xFF1F41BB),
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
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          LihatDetailScreen(
                                                        kosId: kos['id'],
                                                        token: widget.token,
                                                        userData: widget
                                                            .userData, // ✅ Tambahkan ini!
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: Text(
                                                  "Lihat Detail",
                                                  style: GoogleFonts.poppins(
                                                    color:
                                                        const Color(0xFF1F41BB),
                                                    fontWeight: FontWeight.w500,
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF1F41BB),
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Status",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}
