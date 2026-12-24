import 'package:flutter/foundation.dart';

import '../models/hotspot.dart';
import '../services/firms_service.dart';

enum HotspotLoadStatus { idle, loading, loaded, error }

/// Menyimpan state daftar hotspot + status loading, supaya UI (peta,
/// nanti statistik, dsb) tinggal "dengar" provider ini tanpa masing-masing
/// screen manggil API sendiri-sendiri.
class HotspotProvider extends ChangeNotifier {
  HotspotProvider(this._service);

  final FirmsService _service;

  List<Hotspot> _hotspots = [];
  HotspotLoadStatus _status = HotspotLoadStatus.idle;
  String? _errorMessage;

  List<Hotspot> get hotspots => _hotspots;
  HotspotLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;

  /// Bounding box default: cakupan Indonesia secara kasar.
  /// Ganti dengan bounding box wilayah spesifik (mis. Sumsel) kalau mau
  /// fokus ke satu area, atau ambil dari lokasi user (lihat TODO di
  /// map_screen.dart).
  Future<void> loadIndonesiaHotspots({int daysBack = 1}) async {
    _status = HotspotLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getHotspots(
        west: 95.0,
        south: -11.0,
        east: 141.0,
        north: 6.0,
        daysBack: daysBack,
      );
      _hotspots = result;
      _status = HotspotLoadStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = HotspotLoadStatus.error;
    }
    notifyListeners();
  }
}
