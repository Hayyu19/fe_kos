import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

Future<File> compressImage(File file) async {
  final dir = await getTemporaryDirectory();
  final targetPath =
      path.join(dir.path, "${DateTime.now().millisecondsSinceEpoch}.jpg");

  var result = await FlutterImageCompress.compressAndGetFile(
    file.path,
    targetPath,
    quality: 60, // 60% kualitas gambar (cukup tajam, ukuran kecil)
  );

  return File(result!.path);
}

Future<void> saveImage(Uint8List bytes) async {
  final tempDir = await getTemporaryDirectory();
  final filePath = path.join(tempDir.path, 'gambar.jpg');
  final file = File(filePath);

  await file.writeAsBytes(bytes, flush: true);
  print('Disimpan ke: $filePath');
}

class TambahKosScreen extends StatefulWidget {
  final String token;
  const TambahKosScreen({super.key, required this.token});

  @override
  State<TambahKosScreen> createState() => _TambahKosScreenState();
}

class _TambahKosScreenState extends State<TambahKosScreen> {
  final _formKey = GlobalKey<FormState>();
  File? _image;
  final picker = ImagePicker();

  // Controller input
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _tersediaController = TextEditingController();

  String? _selectedGender;
  bool _isLoading = false;

  List<dynamic> _facilities = [];
  List<int> _selectedFacilities = [];

// ✅ Tambahkan ini
  List<XFile> selectedImages = [];

  Future<void> pickImages() async {
    final List<XFile> images = await picker.pickMultiImage();
    setState(() {
      selectedImages = images;
    });
  }

  Future<void> _fetchFacilities() async {
    try {
      final response = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/owner/facilities"),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _facilities = data['data'] ?? data;
        });
      } else {
        debugPrint("Gagal mengambil fasilitas: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error fasilitas: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchFacilities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.black87,
                      size: 22,
                    ),
                  ),
                  Text(
                    "Tambah Kos",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Nama Kos"),
                      _buildInput(_namaController, "Masukkan Nama Kos Kamu"),
                      _buildLabel("Alamat Kos"),
                      _buildInput(
                          _alamatController, "Masukkan Alamat Kos Kamu"),
                      _buildLabel("Deskripsi Kos"),
                      _buildInput(
                          _deskripsiController, "Tambahkan Deskripsi Kos Kamu",
                          maxLines: 3),
                      _buildLabel("Harga Kos"),
                      _buildInput(_hargaController, "Tambahkan Harga Kos Kamu",
                          keyboardType: TextInputType.number),
                      _buildLabel("Gender Kos"),

                      // Dropdown Gender
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration:
                              const InputDecoration(border: InputBorder.none),
                          hint: Text(
                            "Pilih Gender Kos Kamu",
                            style: GoogleFonts.poppins(
                                color: Colors.grey.shade500),
                          ),
                          items: ["Laki-laki", "Perempuan", "Semua"]
                              .map((value) => DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: GoogleFonts.poppins(
                                            color: Colors.black87)),
                                  ))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedGender = value),
                        ),
                      ),

                      _buildLabel("Jumlah Kamar"),
                      _buildInput(
                          _jumlahController, "Masukkan Jumlah Kamar Kamu",
                          keyboardType: TextInputType.number),
                      _buildLabel("Kamar Tersedia"),
                      _buildInput(_tersediaController,
                          "Masukkan Jumlah Kamar yang Tersedia",
                          keyboardType: TextInputType.number),

                      // Fasilitas
                      _buildLabel("Fasilitas Kos"),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: _facilities.isEmpty
                            ? Center(
                                child: Text(
                                  "Memuat fasilitas...",
                                  style: GoogleFonts.poppins(
                                      color: Colors.grey.shade500,
                                      fontSize: 13),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _facilities.map((facility) {
                                      final id = facility['id'];
                                      final name = facility['name'];
                                      final isSelected =
                                          _selectedFacilities.contains(id);

                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedFacilities.remove(id);
                                            } else {
                                              if (_selectedFacilities.length <
                                                  10) {
                                                _selectedFacilities.add(id);
                                              }
                                            }
                                          });
                                        },
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? const Color(0xFF1F41BB)
                                                    .withOpacity(0.15)
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: isSelected
                                                  ? const Color(0xFF1F41BB)
                                                  : Colors.grey.shade300,
                                              width: 1.4,
                                            ),
                                          ),
                                          child: Text(
                                            name,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: isSelected
                                                  ? const Color(0xFF1F41BB)
                                                  : Colors.black87,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "*Anda dapat memilih maksimal 10 fasilitas",
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                      ),

                      _buildLabel("Tambahkan Gambar"),
                      GestureDetector(
                        onTap: pickImages,
                        child: Container(
                          height: 55,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                child: Text(
                                  selectedImages.isEmpty
                                      ? "Unggah Gambar Kos Kamu"
                                      : "${selectedImages.length} Gambar dipilih",
                                  style: GoogleFonts.poppins(
                                      color: Colors.grey.shade600),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(right: 15),
                                child: Icon(Icons.upload_rounded,
                                    color: Color(0xFF1F41BB)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

// ✅ PREVIEW GAMBAR
                      if (selectedImages.isNotEmpty)
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: selectedImages.length,
                            itemBuilder: (context, index) {
                              return Stack(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(right: 10),
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      image: DecorationImage(
                                        image: FileImage(
                                            File(selectedImages[index].path)),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),

                                  // Tombol Hapus
                                  Positioned(
                                    right: 3,
                                    top: 3,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedImages.removeAt(index);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close,
                                            color: Colors.white, size: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F41BB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate())
                                    return;

                                  if (_selectedFacilities.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              "Pilih minimal 1 fasilitas.")),
                                    );
                                    return;
                                  }

                                  setState(() => _isLoading = true);

                                  var request = http.MultipartRequest(
                                    "POST",
                                    Uri.parse(
                                        "http://127.0.0.1:8000/api/owner/kos"),
                                  );

                                  request.headers.addAll({
                                    "Accept": "application/json",
                                    "Authorization": "Bearer ${widget.token}",
                                  });

                                  // DATA TEXT
                                  request.fields['name'] = _namaController.text;
                                  request.fields['address'] =
                                      _alamatController.text;
                                  request.fields['description'] =
                                      _deskripsiController.text;
                                  request.fields['price'] =
                                      _hargaController.text;
                                  request.fields['gender'] =
                                      _selectedGender ?? "Semua";
                                  request.fields['total_rooms'] =
                                      _jumlahController.text;
                                  request.fields['available_rooms'] =
                                      _tersediaController.text;

                                  // ARRAY FASILITAS
                                  for (var f in _selectedFacilities) {
                                    request.fields['facilities[]'] =
                                        f.toString();
                                  }

                                  // MULTIPLE IMAGE
                                  for (var img in selectedImages) {
                                    File originalFile = File(img.path);
                                    File compressedFile =
                                        await compressImage(originalFile);

                                    request.files.add(
                                      await http.MultipartFile.fromPath(
                                        'images[]',
                                        compressedFile.path,
                                        filename:
                                            path.basename(compressedFile.path),
                                      ),
                                    );
                                  }

                                  var response = await request.send();
                                  print("STATUS CODE: ${response.statusCode}");

                                  final respStr =
                                      await response.stream.bytesToString();
                                  print("RESPONSE BODY:");
                                  print(respStr);

                                  setState(() => _isLoading = false);

                                  if (response.statusCode == 200 ||
                                      response.statusCode == 201) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text("Kos berhasil dibuat!")),
                                    );
                                    Navigator.pop(context);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text("Gagal menyimpan kos.")),
                                    );
                                  }
                                },
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : Text(
                                  "Simpan Kos",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            ),

            // Navbar
            // Navbar
            Container(
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFF1F41BB),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    Icons.home_outlined,
                    "Beranda",
                    false,
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/beranda');
                    },
                  ),
                  _buildNavItem(
                    Icons.add_circle,
                    "Tambah",
                    true,
                    onTap: () {
                      // Halaman ini sudah aktif, jadi biarin kosong
                    },
                  ),
                  _buildNavItem(
                    Icons.person_outline,
                    "Profil",
                    false,
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/profil');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 15, bottom: 8),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      );
  Widget _buildInput(TextEditingController controller, String hint,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1F41BB), width: 1.3),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool active,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              color: active ? Colors.white : Colors.white.withOpacity(0.6),
              size: 26),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: active ? Colors.white : Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
