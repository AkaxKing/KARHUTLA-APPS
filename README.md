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

#

## Sumber data

- NASA FIRMS Area API: https://firms.modaps.eosdis.nasa.gov/api/area/
- Dataset VIIRS_SNPP_NRT dipakai karena resolusi lebih tinggi & update tiap
  ~3 jam, cocok untuk pemantauan near-real-time.
