import 'package:flutter/material.dart';
import 'package:karhutla_apps/screens/home_screens.dart';
import 'package:provider/provider.dart';

import 'providers/hotspot_provider.dart';
import 'screens/map_screen.dart';
import 'services/firms_service.dart';
// import 'services/firebase_bootstrap.dart'; // aktifkan setelah setup Firebase (lihat file tsb.)

/// GANTI dengan MAP_KEY gratis dari https://firms.modaps.eosdis.nasa.gov/api/map_key/
/// Jangan commit key asli ke repo publik — sebaiknya pakai
/// --dart-define=FIRMS_MAP_KEY=xxxx lalu baca lewat String.fromEnvironment.
const String kFirmsMapKey = String.fromEnvironment(
  'FIRMS_MAP_KEY',
  defaultValue: 'GANTI_DENGAN_MAP_KEY_KAMU',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Uncomment setelah menjalankan `flutterfire configure`:
  // await initFirebase();

  runApp(const KarhutlaMonitorApp());
}

class KarhutlaMonitorApp extends StatelessWidget {
  const KarhutlaMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HotspotProvider(FirmsService(mapKey: kFirmsMapKey)),
        ),
      ],
      child: MaterialApp(
        title: 'Karhutla Monitor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.deepOrange,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
