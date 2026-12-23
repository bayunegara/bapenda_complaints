import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/complaint.dart';

/// Sumber data pengaduan. Tahap 1: membaca dari asset lokal, bukan API.
class ComplaintService {
  ComplaintService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/data/bapenda_complaints.json';

  /// Simulasi latensi jaringan agar state loading terlihat saat demo.
  static const Duration networkDelay = Duration(milliseconds: 600);

  final AssetBundle _bundle;

  /// Mengambil daftar pengaduan dari asset JSON.
  ///
  /// Melempar [Exception] dengan pesan jelas jika berkas tidak bisa dibaca
  /// atau format JSON/data tidak valid.
  Future<List<Complaint>> fetchComplaints() async {
    final String raw;
    try {
      await Future<void>.delayed(networkDelay);
      raw = await _bundle.loadString(assetPath);
    } catch (e) {
      throw Exception(
        'Gagal membaca berkas data pengaduan ($assetPath). Pastikan berkas '
        'sudah terdaftar di pubspec.yaml. Detail: $e',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      throw Exception('Format JSON pengaduan tidak valid: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception(
        'Format JSON pengaduan tidak valid: objek utama harus berupa Map.',
      );
    }

    try {
      final response = ComplaintResponse.fromJson(decoded);
      return response.complaints;
    } on FormatException catch (e) {
      throw Exception('Format data pengaduan tidak valid: ${e.message}');
    }
  }
}
