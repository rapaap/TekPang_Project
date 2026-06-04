import 'package:flutter/material.dart';
import '../models/booking_models.dart';
import 'form_screen.dart';
import 'waiting_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedLayanan;
  // Controller untuk input jenis motor yang diisi sendiri oleh customer.
  final _jenisMotorCtrl = TextEditingController();

  @override
  void dispose() {
    _jenisMotorCtrl.dispose();
    super.dispose();
  }

  // Daftar jenis layanan otomotif sepeda motor yang relevan.
  static const List<Map<String, dynamic>> _daftarLayanan = [
    {'label': 'Tune Up', 'icon': Icons.settings},
    {'label': 'Ganti Oli', 'icon': Icons.opacity},
    {'label': 'Servis Rem', 'icon': Icons.warning_amber},
    {'label': 'Ganti Ban', 'icon': Icons.circle_outlined},
    {'label': 'Servis Karburator / Injeksi', 'icon': Icons.air},
    {'label': 'Servis Kelistrikan', 'icon': Icons.bolt},
    {'label': 'Ganti Aki', 'icon': Icons.battery_charging_full},
    {'label': 'Servis Mesin', 'icon': Icons.build},
    {'label': 'Ganti Rantai & Gir', 'icon': Icons.link},
    {'label': 'Servis Suspensi', 'icon': Icons.compress},
    {'label': 'Perbaikan Body', 'icon': Icons.directions_bike},
    {'label': 'Lainnya', 'icon': Icons.more_horiz},
  ];

  @override
  Widget build(BuildContext context) {
    final jenisMotor = _jenisMotorCtrl.text.trim();
    final isFormComplete = selectedLayanan != null && jenisMotor.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Teknisi Panggilan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade900,
        actions: [
          // Tombol akses halaman waiting list mekanik
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WaitingListScreen(),
                ),
              ),
              icon: Icon(Icons.people_alt, size: 18, color: Colors.blue.shade700),
              label: Text(
                'Mekanik',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Visual ──────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade50, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.06,
                      child: Icon(
                        Icons.two_wheeler,
                        size: 220,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.two_wheeler,
                            color: Colors.blue.shade700,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Motor bermasalah?',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Mekanik kami siap datang ke lokasi kamu.',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),

                        // ── Tombol Lihat Mekanik ──────────────────────
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WaitingListScreen(),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.shade100),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.shade50,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.engineering,
                                  size: 18,
                                  color: Colors.blue.shade600,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Lihat daftar mekanik kami',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue.shade800,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: Colors.blue.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Form Section ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Pilih Jenis Layanan ────────────────────────────
                  const Text(
                    'Pilih Jenis Layanan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildLayananGrid(),

                  const SizedBox(height: 24),

                  // ── Input Jenis Motor ──────────────────────────────
                  const Text(
                    'Jenis Motor',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Isi jenis/merek motor kamu.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _jenisMotorCtrl,
                    onChanged: (_) => setState(() {}),
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Honda Beat 2021, Yamaha NMAX 2020...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            BorderSide(color: Colors.blue.shade500, width: 2),
                      ),
                      prefixIcon: Icon(
                        Icons.two_wheeler,
                        color: Colors.blue.shade500,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      counterStyle: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),

                  // ── Ringkasan Pesanan ──────────────────────────────
                  if (isFormComplete) ...[
                    const SizedBox(height: 16),
                    _buildRingkasan(),
                  ],

                  const SizedBox(height: 24),

                  // ── Tombol Pesan ───────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isFormComplete
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FormScreen(
                                    booking: BookingModel(
                                      jenisKeperluan: selectedLayanan,
                                      jenisServis: jenisMotor,
                                    ),
                                  ),
                                ),
                              )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: isFormComplete ? 4 : 0,
                      ),
                      child: Text(
                        'Pesan Mekanik',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isFormComplete ? Colors.white : Colors.grey,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Grid pilihan jenis layanan otomotif motor.
  Widget _buildLayananGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.1,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _daftarLayanan.length,
      itemBuilder: (context, index) {
        final item = _daftarLayanan[index];
        final isSelected = selectedLayanan == item['label'];

        return GestureDetector(
          onTap: () => setState(() => selectedLayanan = item['label']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.shade600 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? Colors.blue.shade600
                    : Colors.grey.shade200,
                width: isSelected ? 2 : 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.blue.shade200,
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item['icon'] as IconData,
                  color: isSelected ? Colors.white : Colors.blue.shade600,
                  size: 26,
                ),
                const SizedBox(height: 6),
                Text(
                  item['label'] as String,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black87,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Card ringkasan pesanan sebelum submit.
  Widget _buildRingkasan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 8),
          _buildRingkasanRow(Icons.build, 'Layanan', selectedLayanan ?? ''),
          const SizedBox(height: 4),
          _buildRingkasanRow(
            Icons.two_wheeler,
            'Jenis Motor',
            _jenisMotorCtrl.text.trim(),
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasanRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: Colors.blue.shade600),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            color: Colors.blue.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
