// Model untuk merepresentasikan data mekanik.
// Status mekanik menentukan apakah dia tersedia atau sedang mengerjakan pesanan.
enum MechanicStatus { tersedia, sibuk }

class MechanicModel {
  final String id;
  final String nama;
  final String spesialisasi;
  MechanicStatus status;
  // Nama pelanggan yang sedang dilayani (jika status sibuk).
  String? pelangganAktif;

  MechanicModel({
    required this.id,
    required this.nama,
    required this.spesialisasi,
    this.status = MechanicStatus.tersedia,
    this.pelangganAktif,
  });
}
