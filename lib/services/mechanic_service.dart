import '../models/mechanic_model.dart';

// Service untuk mengelola data mekanik.
// Data ini bersifat statis/lokal untuk simulasi waiting list.
// Pada implementasi nyata, data ini bisa diambil dari API atau database.
class MechanicService {
  // Daftar mekanik dengan data dummy untuk demonstrasi.
  static final List<MechanicModel> _mekaniks = [
    MechanicModel(
      id: 'm1',
      nama: 'Bagas Pras',
      spesialisasi: 'Mesin & Karburator',
      status: MechanicStatus.tersedia,
    ),
    MechanicModel(
      id: 'm2',
      nama: 'Rafa Pratama',
      spesialisasi: 'Kelistrikan Motor',
      status: MechanicStatus.sibuk,
      pelangganAktif: 'Rudi - Ganti Aki',
    ),
    MechanicModel(
      id: 'm3',
      nama: 'Kamil Habib',
      spesialisasi: 'Ban & Rem',
      status: MechanicStatus.tersedia,
    ),
    MechanicModel(
      id: 'm4',
      nama: 'Faiq Galager',
      spesialisasi: 'Tune Up & Servis Rutin',
      status: MechanicStatus.sibuk,
      pelangganAktif: 'Sari - Tune Up',
    ),
    MechanicModel(
      id: 'm5',
      nama: 'Damar Jemping',
      spesialisasi: 'Body & Cat',
      status: MechanicStatus.tersedia,
    ),
  ];

  // Kembalikan semua mekanik yang sedang tersedia.
  static List<MechanicModel> getMekanikTersedia() {
    return _mekaniks
        .where((m) => m.status == MechanicStatus.tersedia)
        .toList();
  }

  // Kembalikan semua mekanik yang sedang sibuk mengerjakan pesanan.
  static List<MechanicModel> getMekanikSibuk() {
    return _mekaniks.where((m) => m.status == MechanicStatus.sibuk).toList();
  }

  // Kembalikan seluruh daftar mekanik.
  static List<MechanicModel> semuaMekanik() => List.unmodifiable(_mekaniks);

  // Hitung jumlah mekanik tersedia.
  static int get jumlahTersedia =>
      _mekaniks.where((m) => m.status == MechanicStatus.tersedia).length;

  // Hitung jumlah mekanik yang sedang sibuk.
  static int get jumlahSibuk =>
      _mekaniks.where((m) => m.status == MechanicStatus.sibuk).length;

  // Tandai mekanik sebagai sibuk setelah pesanan berhasil dikirim.
  // pelangganInfo berisi nama + jenis servis customer untuk ditampilkan di waiting list.
  static void tandaiSibuk(String mekanikId, String pelangganInfo) {
    final index = _mekaniks.indexWhere((m) => m.id == mekanikId);
    if (index != -1) {
      _mekaniks[index].status = MechanicStatus.sibuk;
      _mekaniks[index].pelangganAktif = pelangganInfo;
    }
  }
}
