import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:kos_hunter/screen/status_user.dart';

class BookingPage extends StatefulWidget {
  final int kosId;
  final String token;
  final String kosName;
  final String kosImage;
  final String kosPrice;
  final List fasilitas;
  final Map<String, dynamic> userData; // ✅ Tambahkan userData agar bisa diteruskan

  const BookingPage({
    super.key,
    required this.kosId,
    required this.token,
    required this.kosName,
    required this.kosImage,
    required this.kosPrice,
    required this.fasilitas,
    required this.userData, // ✅ Wajib
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? startDate;
  DateTime? endDate;
  bool isLoading = false;

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  Future<void> _submitBooking() async {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan pilih tanggal masuk dan keluar"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Tanggal keluar tidak boleh sebelum tanggal masuk"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    final url = Uri.parse('http://127.0.0.1:8000/api/society/booking');
    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      },
      body: {
        'kos_id': widget.kosId.toString(),
        'start_date':
            "${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        'end_date':
            "${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
      },
    );

    setState(() => isLoading = false);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonData = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(jsonData['message'] ?? 'Booking berhasil!'),
          backgroundColor: Colors.green,
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => StatusPage(
        bookings: [ // contoh data dummy agar tidak error
          {
            'name': widget.kosName,
            'image': widget.kosImage,
            'price': widget.kosPrice,
            'status': 'Menunggu Verifikasi',
          }
        ],
        userData: {}, // kamu bisa isi data user sebenarnya di sini
        token: widget.token,
      ),
    ),
  );
});
;
    } else {
      debugPrint(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal membuat booking"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Kos")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                widget.kosImage,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              widget.kosName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              "Rp ${widget.kosPrice}/bulan",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 16),
            const Text(
              "Fasilitas",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            ...widget.fasilitas
                .map((f) => Text("- $f", style: const TextStyle(fontSize: 14)))
                .toList(),

            const SizedBox(height: 24),
            const Text("Pilih Tanggal Masuk",
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => _selectDate(context, true),
              child: Text(
                startDate == null
                    ? "Belum dipilih"
                    : "${startDate!.day}/${startDate!.month}/${startDate!.year}",
              ),
            ),
            const SizedBox(height: 10),
            const Text("Pilih Tanggal Keluar",
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => _selectDate(context, false),
              child: Text(
                endDate == null
                    ? "Belum dipilih"
                    : "${endDate!.day}/${endDate!.month}/${endDate!.year}",
              ),
            ),
            const SizedBox(height: 40),

            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 100, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isLoading ? null : _submitBooking,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Lanjutkan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
