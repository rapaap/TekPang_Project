import 'package:flutter/material.dart';
import '../models/booking_models.dart';
import '../services/booking_service.dart';
import 'success_screen.dart';

// FormScreen menampilkan halaman konfirmasi sebelum data dikirim.
// Pengguna dapat mengisi detail masalah dan nomor WhatsApp.
class FormScreen extends StatefulWidget {
  // Menerima objek booking dari halaman HomeScreen.
  final BookingModel booking;
  const FormScreen({super.key, required this.booking});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  // Controller untuk input deskripsi masalah.
  final _descCtrl = TextEditingController();
  // Controller untuk input nomor WhatsApp.
  final _waCtrl = TextEditingController();
  // Menandai apakah aplikasi sedang memproses submit.
  bool _isLoading = false;

  @override
  void dispose() {
    // Bersihkan controller saat widget dihapus untuk mencegah memory leak.
    _descCtrl.dispose();
    _waCtrl.dispose();
    super.dispose();
  }

  void _prosesSubmit() async {
    // Validasi input sebelum submit.
    final deskripsi = _descCtrl.text.trim();
    final noWa = _waCtrl.text.trim();

    if (deskripsi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi detail masalah terlebih dahulu.')),
      );
      return;
    }
    if (noWa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi nomor WhatsApp terlebih dahulu.')),
      );
      return;
    }

    // Tampilkan loading selama proses submit.
    // Ini mencegah pengguna menekan tombol berulang kali.
    setState(() => _isLoading = true);

    // Buat model baru dengan data lengkap untuk dikirim ke service.
    final bookingData = BookingModel(
      jenisKeperluan: widget.booking.jenisKeperluan,
      tingkatKesulitan: widget.booking.tingkatKesulitan,
      deskripsi: deskripsi,
      noWhatsapp: noWa,
    );

    // Panggil service untuk menyimpan/mengirim data.
    // Service ini bertanggung jawab membuat pesan WhatsApp dan membuka aplikasi.
    final bool sukses = await BookingService.simpanDataKeSistem(bookingData);

    // Pastikan widget masih tersedia sebelum mengubah state.
    if (!mounted) return;

    setState(() => _isLoading = false);

    if (sukses) {
      // Jika berhasil, buka halaman sukses dan ganti route saat ini.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SuccessScreen()),
      );
    } else {
      // Tampilkan pesan error jika WhatsApp tidak dapat dibuka.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal membuka WhatsApp. Pastikan WhatsApp sudah terpasang di perangkat.',
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Konfirmasi Pesanan")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Ringkasan Layanan:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                // Tampilkan ringkasan jenis layanan dan tingkat kesulitan.
                // Ini membantu pengguna memastikan pilihan sebelum submit.
                "${widget.booking.jenisKeperluan} - ${widget.booking.tingkatKesulitan}",
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Jelaskan detail masalah",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _waCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Nomor WhatsApp",
                  prefixText: "+62 ",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  // Tombol disable saat sedang memproses.
                  // Ini mencegah submit ganda dan menunjukkan status loading.
                  onPressed: _isLoading ? null : _prosesSubmit,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("SUBMIT PESANAN"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
