import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;

import '../models/hotspot.dart';

/// Service untuk mengambil data titik panas dari NASA FIRMS Area API.
///
/// Dokumentasi resmi: https://firms.modaps.eosdis.nasa.gov/api/area/
///
/// Kamu WAJIB daftar MAP_KEY gratis di:
/// https://firms.modaps.eosdis.nasa.gov/api/map_key/
/// lalu isi di bawah (atau lebih baik: simpan di --dart-define / .env,
/// jangan di-hardcode & jangan di-commit ke git publik).
class FirmsService {
  FirmsService({required this.mapKey});

  final String mapKey;

  static const _baseUrl = 'https://firms.modaps.eosdis.nasa.gov/api/area/csv';

  /// Sumber satelit yang didukung FIRMS, yang paling relevan untuk
  /// pemantauan karhutla real-time di Indonesia adalah VIIRS_SNPP_NRT
  /// (resolusi lebih tinggi, update tiap ~3 jam).
  static const defaultSource = 'VIIRS_SNPP_NRT';

  /// Ambil titik panas dalam bounding box [west, south, east, north]
  /// untuk [daysBack] hari ke belakang (maksimum 10 menurut API FIRMS).
  ///
  /// Contoh bounding box untuk Sumatera Selatan (sekitar Palembang):
  /// west: 102.0, south: -5.0, east: 106.0, north: -1.0
  Future<List<Hotspot>> getHotspots({
    required double west,
    required double south,
    required double east,
    required double north,
    int daysBack = 1,
    String source = defaultSource,
  }) async {
    final bbox = '$west,$south,$east,$north';
    final url = Uri.parse(
      '$_baseUrl/$mapKey/$source/$bbox/$daysBack',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw FirmsException(
        'Gagal mengambil data FIRMS (status ${response.statusCode}). '
        'Cek MAP_KEY atau koneksi internet.',
      );
    }

    final body = response.body.trim();

    // FIRMS mengembalikan pesan error sebagai teks biasa (bukan CSV)
    // ketika MAP_KEY salah/kuota habis, misalnya "Invalid MAP_KEY".
    if (body.isEmpty || body.toLowerCase().contains('invalid')) {
      throw FirmsException('Respons tidak valid dari FIRMS: $body');
    }

    return _parseCsv(body);
  }

  List<Hotspot> _parseCsv(String csvBody) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvBody);
    if (rows.isEmpty) return [];

    final header = rows.first.map((e) => e.toString().trim()).toList();

    final hotspots = <Hotspot>[];
    for (final row in rows.skip(1)) {
      if (row.length != header.length) continue; // baris rusak, lewati

      final map = <String, String>{
        for (var i = 0; i < header.length; i++) header[i]: row[i].toString(),
      };
      hotspots.add(Hotspot.fromCsvRow(map));
    }
    return hotspots;
  }
}

class FirmsException implements Exception {
  FirmsException(this.message);
  final String message;

  @override
  String toString() => 'FirmsException: $message';
}
