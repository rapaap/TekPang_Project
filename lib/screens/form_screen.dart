import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/booking_models.dart';
import '../models/mechanic_model.dart';
import '../services/booking_service.dart';
import '../services/mechanic_service.dart';
import 'success_screen.dart';

// FormScreen — halaman konfirmasi pesanan.
// Customer memilih mekanik, mengambil lokasi GPS, mengisi detail, lalu submit.
class FormScreen extends StatefulWidget {
  final BookingModel booking;
  const FormScreen({super.key, required this.booking});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _descCtrl = TextEditingController();
  final _waCtrl   = TextEditingController();

  bool _isLoading       = false;
  bool _isLoadingLokasi = false;

  MechanicModel? _mekanikDipilih;
  double? _latitude;
  double? _longitude;

  // Daftar semua mekanik untuk dipilih.
  late List<MechanicModel> _semuaMekanik;

  @override
  void initState() {
    super.initState();
    _semuaMekanik = MechanicService.semuaMekanik().toList();
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _waCtrl.dispose();
    super.dispose();
  }

  // ── Ambil Lokasi GPS ─────────────────────────────────────────────────────
  Future<void> _ambilLokasi() async {
    setState(() => _isLoadingLokasi = true);

    try {
      // Cek apakah layanan lokasi aktif di perangkat.
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('GPS tidak aktif. Aktifkan lokasi di pengaturan perangkat.', isError: true);
        return;
      }

      // Cek dan minta izin lokasi jika belum diberikan.
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackBar('Izin lokasi ditolak. Mohon izinkan akses lokasi.', isError: true);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showSnackBar(
          'Izin lokasi diblokir. Buka Pengaturan untuk mengizinkan akses lokasi.',
          isError: true,
        );
        return;
      }

      // Ambil posisi saat ini dengan akurasi tinggi.
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      setState(() {
        _latitude  = pos.latitude;
        _longitude = pos.longitude;
      });
      _showSnackBar('Lokasi berhasil diambil.', isError: false);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Gagal mengambil lokasi: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _isLoadingLokasi = false);
    }
  }

  void _showSnackBar(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Proses Submit ────────────────────────────────────────────────────────
  Future<void> _prosesSubmit() async {
    final deskripsi = _descCtrl.text.trim();
    final noWa      = _waCtrl.text.trim();

    if (_mekanikDipilih == null) {
      _showSnackBar('Mohon pilih mekanik terlebih dahulu.', isError: true);
      return;
    }
    if (deskripsi.isEmpty) {
      _showSnackBar('Mohon isi detail masalah terlebih dahulu.', isError: true);
      return;
    }
    if (noWa.isEmpty) {
      _showSnackBar('Mohon isi nomor WhatsApp terlebih dahulu.', isError: true);
      return;
    }
    if (_latitude == null || _longitude == null) {
      _showSnackBar('Mohon ambil lokasi kamu terlebih dahulu.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final bookingData = BookingModel(
      jenisKeperluan: widget.booking.jenisKeperluan,
      jenisServis:    widget.booking.jenisServis,
      deskripsi:      deskripsi,
      noWhatsapp:     noWa,
      namaMekanik:    _mekanikDipilih!.nama,
      latitude:       _latitude,
      longitude:      _longitude,
    );

    final bool sukses = await BookingService.simpanDataKeSistem(bookingData);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (sukses) {
      // Tandai mekanik yang dipilih sebagai sibuk sebelum pindah halaman.
      // Ini memperbarui status di waiting list secara real-time.
      final info = '$noWa - ${widget.booking.jenisServis ?? widget.booking.jenisKeperluan ?? 'Servis'}';
      MechanicService.tandaiSibuk(_mekanikDipilih!.id, info);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SuccessScreen()),
      );
    } else {
      _showSnackBar(
        'Gagal membuka WhatsApp. Pastikan WhatsApp sudah terpasang.',
        isError: true,
      );
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Konfirmasi Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade900,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Ringkasan Layanan ──────────────────────────────────────
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(Icons.receipt_long, 'Ringkasan Layanan'),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.build, 'Layanan',
                      widget.booking.jenisKeperluan ?? '-'),
                  const SizedBox(height: 6),
                  _buildInfoRow(Icons.two_wheeler, 'Jenis Motor',
                      widget.booking.jenisServis ?? '-'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Pilih Mekanik ──────────────────────────────────────────
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(Icons.person_search, 'Pilih Mekanik'),
                  const SizedBox(height: 12),
                  ..._semuaMekanik.map((m) => _buildMekanikOption(m)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Lokasi Customer ────────────────────────────────────────
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(Icons.location_on, 'Lokasi Kamu'),
                  const SizedBox(height: 8),
                  if (_latitude != null && _longitude != null)
                    _buildLokasiInfo()
                  else
                    Text(
                      'Lokasi belum diambil. Tekan tombol di bawah untuk mendeteksi posisimu.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _isLoadingLokasi ? null : _ambilLokasi,
                      icon: _isLoadingLokasi
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.blue.shade600,
                              ),
                            )
                          : Icon(
                              _latitude != null
                                  ? Icons.my_location
                                  : Icons.location_searching,
                              size: 18,
                            ),
                      label: Text(
                        _isLoadingLokasi
                            ? 'Mendeteksi lokasi...'
                            : _latitude != null
                                ? 'Perbarui Lokasi'
                                : 'Ambil Lokasi Saya',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue.shade700,
                        side: BorderSide(color: Colors.blue.shade300, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Detail Masalah & Nomor WA ──────────────────────────────
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(Icons.description, 'Detail Pesanan'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Detail masalah motor',
                      hintText: 'Ceritakan kondisi motor kamu...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            BorderSide(color: Colors.blue.shade500, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      prefixIcon:
                          Icon(Icons.notes, color: Colors.blue.shade400),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _waCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor WhatsApp',
                      hintText: '8xxxxxxxxxx',
                      prefixText: '+62 ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            BorderSide(color: Colors.blue.shade500, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      prefixIcon:
                          Icon(Icons.phone, color: Colors.blue.shade400),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Tombol Submit ──────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _prosesSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Kirim Pesanan via WhatsApp',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Helpers UI ───────────────────────────────────────────────────────────

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.blue.shade700),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade900,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.blue.shade400),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Card pilihan mekanik — tap untuk memilih.
  Widget _buildMekanikOption(MechanicModel mekanik) {
    final isSelected = _mekanikDipilih?.id == mekanik.id;

    return GestureDetector(
      onTap: () => setState(() => _mekanikDipilih = mekanik),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue.shade400 : Colors.grey.shade200,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blue.shade100
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                color: isSelected
                    ? Colors.blue.shade700
                    : Colors.grey.shade500,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mekanik.nama,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isSelected
                          ? Colors.blue.shade900
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mekanik.spesialisasi,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            // Checkmark
            if (isSelected)
              Icon(Icons.check_circle, color: Colors.blue.shade600, size: 22)
            else
              Icon(Icons.radio_button_unchecked,
                  color: Colors.grey.shade400, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildLokasiInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lokasi terdeteksi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.green.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lat: ${_latitude!.toStringAsFixed(6)}\nLng: ${_longitude!.toStringAsFixed(6)}',
                  style: TextStyle(fontSize: 12, color: Colors.green.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
