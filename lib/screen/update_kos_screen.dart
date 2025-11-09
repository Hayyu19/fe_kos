import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class UpdateKosScreen extends StatefulWidget {
  final int kosId;
  final String token;

  const UpdateKosScreen({
    super.key,
    required this.kosId,
    required this.token,
  });

  @override
  State<UpdateKosScreen> createState() => _UpdateKosScreenState();
}

class _UpdateKosScreenState extends State<UpdateKosScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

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
        final data = jsonDecode(response.body)['data'];

        setState(() {
          nameController.text = data['name'] ?? '';
          priceController.text = data['price'].toString();
          addressController.text = data['address'] ?? '';
          genderController.text = data['gender'] ?? '';
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memuat data kos.")),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Tidak dapat terhubung ke server!")),
      );
    }
  }

  Future<void> updateKos() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/kos/${widget.kosId}");

    try {
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': nameController.text,
          'price': priceController.text,
          'address': addressController.text,
          'gender': genderController.text,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Kos berhasil diperbarui!")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memperbarui kos!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Kesalahan saat menghubungi server!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Update Kos", style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF1F41BB),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Nama Kos"),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: "Harga / bulan"),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: addressController,
                      decoration: const InputDecoration(labelText: "Alamat"),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: genderController,
                      decoration: const InputDecoration(labelText: "Gender (Putra / Putri / Campur)"),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: updateKos,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F41BB),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        "Update Kos",
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
