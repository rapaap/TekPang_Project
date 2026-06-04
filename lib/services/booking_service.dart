import 'package:url_launcher/url_launcher.dart';
import '../models/booking_models.dart';

class BookingService {
  // Nomor admin tujuan pesan WhatsApp.
  // Pastikan menggunakan format internasional, misalnya 62 untuk Indonesia.
  static const String _adminPhone = "62895336740040";

  static Future<bool> simpanDataKeSistem(BookingModel data) async {
    try {
      await kirimKeWhatsApp(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> kirimKeWhatsApp(BookingModel data) async {
    // Gunakan nilai default jika ada field yang null.
    final layanan = data.jenisKeperluan ?? '-';
    final servis = data.jenisServis ?? '-';
    final masalah = data.deskripsi ?? '-';
    final kontak = data.noWhatsapp ?? '-';
    final mekanik = data.namaMekanik ?? '-';

    // Buat baris lokasi jika koordinat tersedia.
    String lokasiInfo = '-';
    if (data.latitude != null && data.longitude != null) {
      final lat = data.latitude!.toStringAsFixed(6);
      final lng = data.longitude!.toStringAsFixed(6);
      lokasiInfo = 'https://maps.google.com/?q=$lat,$lng';
    }

    final String pesan =
        "Halo Admin, ada pesanan masuk:\n\n"
        "*Layanan:* $layanan\n"
        "*Jenis Motor:* $servis\n"
        "*Detail Masalah:* $masalah\n"
        "*Mekanik Dipilih:* $mekanik\n"
        "*Kontak WA:* $kontak\n"
        "*Lokasi Customer:* $lokasiInfo";

    final whatsappAppUri = Uri.parse(
      "whatsapp://send?phone=$_adminPhone&text=${Uri.encodeComponent(pesan)}",
    );
    final whatsappWebUri = Uri.parse(
      "https://api.whatsapp.com/send?phone=$_adminPhone&text=${Uri.encodeComponent(pesan)}",
    );

    if (await canLaunchUrl(whatsappAppUri)) {
      await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(whatsappWebUri)) {
      await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception(
        'Tidak dapat membuka WhatsApp. Pastikan WhatsApp sudah terpasang.',
      );
    }
  }
}
