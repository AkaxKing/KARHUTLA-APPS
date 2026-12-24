# Karhutla Monitor

Aplikasi Flutter untuk memantau titik panas (hotspot) kebakaran hutan dan lahan
di Indonesia, menggunakan data satelit NASA FIRMS.

## Yang sudah dibuat (bagian inti/kompleks)

- **`lib/models/hotspot.dart`** — model data hotspot + parsing baris CSV FIRMS
  (termasuk penanganan 2 nama kolom brightness yang beda antara MODIS & VIIRS).
- **`lib/services/firms_service.dart`** — service fetch & parsing data dari
  NASA FIRMS Area API (bounding box, error handling untuk MAP_KEY invalid, dll).
- **`lib/providers/hotspot_provider.dart`** — state management (loading/error/
  loaded) pakai Provider, supaya UI tinggal "dengar" tanpa fetch manual.
- **`lib/screens/map_screen.dart`** — peta interaktif (OpenStreetMap, gratis
  tanpa API key) dengan marker berwarna sesuai tingkat keparahan (FRP), plus
  detail popup saat marker di-tap.
- **`lib/services/firebase_bootstrap.dart`** — skeleton + panduan setup
  Firebase (Auth, Firestore, Storage).

## Setup awal

```bash
flutter pub get
```

1. **Dapatkan MAP_KEY NASA FIRMS (gratis):**
   https://firms.modaps.eosdis.nasa.gov/api/map_key/
   Jalankan app dengan:
   ```bash
   flutter run --dart-define=FIRMS_MAP_KEY=key_kamu_disini
   ```

2. **Setup Firebase** (ikuti instruksi lengkap di dalam
   `lib/services/firebase_bootstrap.dart`):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## Yang perlu kamu lanjutkan sendiri

Sengaja saya sisakan bagian yang lebih mudah-sedang supaya kamu yang kerjakan
(bagus untuk latihan) — tapi sudah saya kasih TODO & struktur data yang
disarankan di komentar kode:

1. **Statistik & grafik tren** — buat `lib/screens/stats_screen.dart`, pakai
   package `fl_chart` (tambahkan ke pubspec.yaml), ambil data dari
   `HotspotProvider.hotspots` yang sudah ada, lalu group-by tanggal atau
   wilayah untuk bikin bar/line chart.

2. **Laporan manual warga** — buat `lib/screens/report_screen.dart` dengan
   form (lokasi otomatis dari GPS + deskripsi + ambil foto dari kamera/galeri
   pakai `image_picker`), simpan ke Firestore collection `laporan_karhutla`
   (struktur field sudah ada di komentar `firebase_bootstrap.dart`), dan foto
   ke Firebase Storage.

3. **Notifikasi area terdekat** — tambahkan `geolocator` (sudah ada di
   pubspec) untuk ambil posisi user, hitung jarak ke tiap hotspot (rumus
   Haversine atau pakai `Geolocator.distanceBetween`), lalu kalau ada yang
   < radius tertentu (misal 10km), tampilkan notifikasi pakai
   `flutter_local_notifications`.

4. **Navigasi antar screen** — tambahkan `BottomNavigationBar` di
   `main.dart`/buat `HomeScreen` yang menghubungkan Peta, Statistik, Laporan.

## Sumber data

- NASA FIRMS Area API: https://firms.modaps.eosdis.nasa.gov/api/area/
- Dataset VIIRS_SNPP_NRT dipakai karena resolusi lebih tinggi & update tiap
  ~3 jam, cocok untuk pemantauan near-real-time.
