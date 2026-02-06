import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class NFCService {
  // Secret Key yang harus sama di kedua HP (Simetris)
  static const String _secretKey = "PALMASERASIH_SECRET_KEY";
  // static const String _secretKey = "SECRET_KEY";

  // Konfigurasi: HMAC-SHA256 selalu menghasilkan 32 bytes
  static const int _signatureLength = 32;

  // --- LOGIKA HP A: Menulis ke NFC ---
  static Uint8List encode(String message) {
    // Ubah pesan ke Bytes
    final messageBytes = utf8.encode(message);
    // Buat Signature menggunakan HMAC-SHA256
    final key = utf8.encode(_secretKey);
    final hmacSha256 = Hmac(sha256, key);
    final signature = hmacSha256.convert(messageBytes).bytes;
    // Gabungkan semua: [Timestamp + Message + Signature]
    Uint8List finalPacket = Uint8List.fromList([...messageBytes, ...signature]);
    return finalPacket;
  }

  // --- LOGIKA HP B: Membaca dari NFC ---
  static String decode(Uint8List rawData) {
    // Validasi panjang input
    if (rawData.length < _signatureLength) {
      throw Exception("⚠️ PERINGATAN: Data NFC tidak valid (terlalu pendek).");
    }

    // Pisahkan Signature (32 byte terakhir)
    int splitIndex = rawData.length - _signatureLength;
    Uint8List receivedData = rawData.sublist(0, splitIndex);
    Uint8List receivedSignature = rawData.sublist(splitIndex);
    String message = utf8.decode(receivedData);

    // Hitung Ulang Signature untuk Verifikasi Integritas
    final key = utf8.encode(_secretKey);
    final hmacSha256 = Hmac(sha256, key);
    final computedSignature = hmacSha256.convert(receivedData);

    // Bandingkan Signature byte-per-byte (lebih aman)
    final computed = computedSignature.bytes;
    if (computed.length != receivedSignature.length) {
      throw Exception(
        "⚠️ PERINGATAN: Integritas Data Melanggar! Data telah diubah oleh pihak ketiga.",
      );
    }
    for (int i = 0; i < computed.length; i++) {
      if (computed[i] != receivedSignature[i]) {
        throw Exception(
          "⚠️ PERINGATAN: Integritas Data Melanggar! Data telah diubah oleh pihak ketiga.",
        );
      }
    }

    return message;
  }
}
