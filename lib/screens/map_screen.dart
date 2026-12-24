import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/hotspot.dart';
import '../providers/hotspot_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch data begitu screen dibuka. addPostFrameCallback supaya
    // context Provider sudah siap sebelum kita panggil notifyListeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotspotProvider>().loadIndonesiaHotspots();
    });
  }

  Color _colorForSeverity(String severity) {
    switch (severity) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.yellow.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Titik Panas Karhutla'),
        actions: [
          Consumer<HotspotProvider>(
            builder: (context, provider, _) => IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Muat ulang data',
              onPressed: provider.status == HotspotLoadStatus.loading
                  ? null
                  : () => provider.loadIndonesiaHotspots(),
            ),
          ),
        ],
      ),
      body: Consumer<HotspotProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case HotspotLoadStatus.idle:
            case HotspotLoadStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case HotspotLoadStatus.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(
                        provider.errorMessage ?? 'Terjadi kesalahan.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => provider.loadIndonesiaHotspots(),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              );
            case HotspotLoadStatus.loaded:
              return _buildMap(provider.hotspots);
          }
        },
      ),
    );
  }

  Widget _buildMap(List<Hotspot> hotspots) {
    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(-2.5, 118.0), // tengah Indonesia (kasar)
        initialZoom: 4.5,
      ),
      children: [
        // OpenStreetMap: gratis, tanpa perlu API key (beda dengan Google Maps).
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.axakinrejo.karhutla_monitor',
        ),
        MarkerLayer(
          markers: hotspots.map((h) {
            return Marker(
              point: LatLng(h.latitude, h.longitude),
              width: 14,
              height: 14,
              child: GestureDetector(
                onTap: () => _showHotspotDetail(context, h),
                child: Container(
                  decoration: BoxDecoration(
                    color: _colorForSeverity(h.severity).withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showHotspotDetail(BuildContext context, Hotspot h) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Titik Panas (${h.severity.toUpperCase()})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('Lokasi: ${h.latitude.toStringAsFixed(4)}, ${h.longitude.toStringAsFixed(4)}'),
            Text('Waktu deteksi (UTC): ${h.acquiredAt}'),
            Text('Satelit: ${h.satellite}'),
            Text('Keyakinan deteksi: ${h.confidence}'),
            Text('FRP (daya radiatif api): ${h.frp} MW'),
          ],
        ),
      ),
    );
  }
}

// TODO (lanjutkan sendiri — ini bagian yang relatif mudah):
// 1. Pakai package `geolocator` untuk ambil posisi user, lalu ganti
//    bounding box di HotspotProvider jadi area di sekitar user saja
//    (misal radius 50km) supaya lebih relevan & request lebih ringan.
// 2. Tambah legend warna (merah/oranye/kuning) di pojok peta.
// 3. Tambah filter by tanggal (daysBack) lewat dropdown di AppBar.
