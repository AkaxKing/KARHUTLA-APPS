import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:karhutla_apps/providers/hotspot_provider.dart';
import 'package:karhutla_apps/screens/map_screen.dart';
import 'package:karhutla_apps/services/firms_service.dart';

void main() {
  testWidgets('MapScreen menampilkan AppBar judul', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => HotspotProvider(FirmsService(mapKey: 'test')),
          ),
        ],
        child: const MaterialApp(home: MapScreen()),
      ),
    );

    expect(find.text('Peta Titik Panas Karhutla'), findsOneWidget);
  });
}