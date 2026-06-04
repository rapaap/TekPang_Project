// Model data untuk menyimpan detail booking pengguna.
// Digunakan untuk mengirim data antar halaman.
class BookingModel {
  // Jenis layanan yang dipilih, seputar kebutuhan servis sepeda motor.
  String? jenisKeperluan;
  // Jenis servis spesifik yang diisi sendiri oleh customer.
  String? jenisServis;
  // Deskripsi masalah tambahan yang diisi pengguna.
  String? deskripsi;
  // Nomor WhatsApp pengguna untuk dikirimkan ke admin.
  String? noWhatsapp;
  // Nama mekanik yang dipilih customer.
  String? namaMekanik;
  // Koordinat lokasi customer (latitude, longitude).
  double? latitude;
  double? longitude;

  BookingModel({
    this.jenisKeperluan,
    this.jenisServis,
    this.deskripsi,
    this.noWhatsapp,
    this.namaMekanik,
    this.latitude,
    this.longitude,
  });
}
