import 'package:url_launcher/url_launcher.dart';
import '../models/booking_models.dart';

class BookingService {
  // Nomor admin tujuan pesan WhatsApp.
  // Pastikan menggunakan format internasional, misalnya 62 untuk Indonesia.
  static const String _adminPhone = "62895336740040";

  static Future<bool> simpanDataKeSistem(BookingModel data) async {
    try {
      // Coba kirim data lewat WhatsApp.
      // Jika berhasil, kembalikan true.
      await kirimKeWhatsApp(data);
      return true;
    } catch (e) {
      // Jika terjadi error, tangkap dan kembalikan false.
      // Error bisa terjadi jika WhatsApp tidak dapat dibuka.
      return false;
    }
  }

  static Future<void> kirimKeWhatsApp(BookingModel data) async {
    // Gunakan nilai default jika ada field yang null untuk menghindari teks "null".
    final layanan = data.jenisKeperluan ?? '-';
    final tingkat = data.tingkatKesulitan ?? '-';
    final masalah = data.deskripsi ?? '-';
    final kontak = data.noWhatsapp ?? '-';

    final String pesan =
        "Halo Admin, Saya butuh teknisi:\n\n"
        "*Layanan:* $layanan\n"
        "*Tingkat:* $tingkat\n"
        "*Masalah:* $masalah\n"
        "*Kontak WA:* $kontak";

    final whatsappAppUri = Uri.parse(
      "whatsapp://send?phone=$_adminPhone&text=${Uri.encodeComponent(pesan)}",
    );
    final whatsappWebUri = Uri.parse(
      "https://api.whatsapp.com/send?phone=$_adminPhone&text=${Uri.encodeComponent(pesan)}",
    );

    if (await canLaunchUrl(whatsappAppUri)) {
      // Jika WhatsApp terpasang, gunakan skema aplikasi WhatsApp.
      await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(whatsappWebUri)) {
      // Jika aplikasi tidak tersedia, buka WhatsApp Web sebagai fallback.
      await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
    } else {
      // Jika tidak ada cara untuk membuka WhatsApp, lempar exception.
      // Ini mencegah false success — pengguna akan tahu pengiriman gagal.
      throw Exception(
        'Tidak dapat membuka WhatsApp. Pastikan WhatsApp sudah terpasang.',
      );
    }
  }
}
