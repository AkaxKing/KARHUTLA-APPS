import 'package:firebase_core/firebase_core.dart';

/// Skeleton inisialisasi Firebase.
///
/// Cara melengkapi (bagian ini sengaja saya serahkan ke kamu karena
/// butuh akun Firebase Console milikmu sendiri):
///
/// 1. Buat project di https://console.firebase.google.com
/// 2. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
/// 3. Jalankan `flutterfire configure` di root project ini.
///    Perintah ini otomatis men-generate file `lib/firebase_options.dart`
///    dan mendaftarkan app Android/iOS/Web ke project Firebase-mu.
/// 4. Di main.dart, ganti pemanggilan `Firebase.initializeApp()` di bawah
///    menjadi:
///      await Firebase.initializeApp(
///        options: DefaultFirebaseOptions.currentPlatform,
///      );
///    (import 'firebase_options.dart' yang ter-generate).
/// 5. Aktifkan Authentication (mis. Email/Password atau Google Sign-In)
///    dan buat Firestore database (mode test dulu untuk development)
///    dari Firebase Console.
///
/// Setelah itu, struktur koleksi Firestore yang disarankan untuk fitur
/// "laporan manual warga" (belum diimplementasi di sini):
///
///   laporan_karhutla/
///     {reportId}/
///       userId: string
///       latitude: number
///       longitude: number
///       deskripsi: string
///       fotoUrl: string        (dari Firebase Storage)
///       createdAt: timestamp
///       status: string         ("baru" | "diverifikasi" | "ditindaklanjuti")
Future<void> initFirebase() async {
  await Firebase.initializeApp();
}
