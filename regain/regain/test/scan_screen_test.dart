import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:regain/features/scan/provider/scan_provider.dart';
import 'package:regain/features/scan/screens/scan_screen.dart';

void main() {
  testWidgets('scan screen fits a wide, short viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1260, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ScanProvider(),
        child: const MaterialApp(home: ScanScreen()),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
