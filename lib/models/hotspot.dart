/// Model untuk satu titik panas (hotspot) hasil deteksi satelit.
///
/// Field mengikuti nama kolom standar pada output NASA FIRMS
/// (VIIRS/MODIS, format CSV area API):
/// latitude, longitude, bright_ti4 / brightness, scan, track,
/// acq_date, acq_time, satellite, confidence, frp (fire radiative power), daynight
class Hotspot {
  final double latitude;
  final double longitude;
  final double brightness; // tingkat kecerahan termal (indikasi intensitas api)
  final DateTime acquiredAt; // gabungan acq_date + acq_time
  final String satellite;
  final String confidence; // "low" / "nominal" / "high" (VIIRS) atau 0-100 (MODIS)
  final double frp; // Fire Radiative Power (MW) — indikasi besar energi kebakaran
  final String dayNight; // 'D' atau 'N'

  Hotspot({
    required this.latitude,
    required this.longitude,
    required this.brightness,
    required this.acquiredAt,
    required this.satellite,
    required this.confidence,
    required this.frp,
    required this.dayNight,
  });

  /// Parse satu baris CSV FIRMS (sudah dalam bentuk Map header->value).
  factory Hotspot.fromCsvRow(Map<String, String> row) {
    // NASA FIRMS kadang menamai kolom kecerahan "brightness" (MODIS)
    // atau "bright_ti4" (VIIRS) — coba keduanya.
    final brightnessRaw = row['brightness'] ?? row['bright_ti4'] ?? '0';

    final date = row['acq_date'] ?? '';
    final timeRaw = (row['acq_time'] ?? '0').padLeft(4, '0'); // format "HHmm"
    final hour = int.tryParse(timeRaw.substring(0, 2)) ?? 0;
    final minute = int.tryParse(timeRaw.substring(2, 4)) ?? 0;

    DateTime acquiredAt;
    try {
      final d = DateTime.parse(date); // yyyy-MM-dd
      acquiredAt = DateTime.utc(d.year, d.month, d.day, hour, minute);
    } catch (_) {
      acquiredAt = DateTime.now().toUtc();
    }

    return Hotspot(
      latitude: double.tryParse(row['latitude'] ?? '') ?? 0,
      longitude: double.tryParse(row['longitude'] ?? '') ?? 0,
      brightness: double.tryParse(brightnessRaw) ?? 0,
      acquiredAt: acquiredAt,
      satellite: row['satellite'] ?? '-',
      confidence: row['confidence'] ?? '-',
      frp: double.tryParse(row['frp'] ?? '') ?? 0,
      dayNight: row['daynight'] ?? '-',
    );
  }

  /// Dipakai untuk mewarnai marker di peta: makin tinggi FRP, makin "parah".
  /// < 10 MW  -> low
  /// 10-50 MW -> medium
  /// > 50 MW  -> high
  String get severity {
    if (frp > 50) return 'high';
    if (frp > 10) return 'medium';
    return 'low';
  }
}
