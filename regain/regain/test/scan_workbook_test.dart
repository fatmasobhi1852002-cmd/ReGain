import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regain/features/scan/data/scan_workbook.dart';
import 'package:regain/features/scan/models/scanned_item.dart';
import 'package:regain/features/scan/provider/scan_provider.dart';

void main() {
  test('exports ML Kit labels and numeric confidence to an XLSX workbook',
      () async {
    final file = await createScanWorkbook([
      ScanRecord(
        const ScannedItem(
          name: 'Paper / Carton',
          plasticType: 'Possible paper fiber',
          resinCode: '',
          confidence: 87.5,
          detectedLabel: 'Cardboard',
          greenPoints: 0,
          co2Offset: 0,
          funFact: '',
          prepSteps: [],
          nearbyPoint: '',
          nearbyDistance: '',
        ),
        DateTime.utc(2026, 12, 4),
      ),
    ]);
    addTearDown(() async {
      final workbook = File(file.path);
      await workbook.delete();
      await workbook.parent.delete();
    });
    expect(file.name, 'ReGain-Recycling-Scans.xlsx');
    final decoded = Excel.decodeBytes(await file.readAsBytes());
    final sheet = decoded.tables['Recycling scans']!;
    expect(sheet.rows[1][2]!.value, TextCellValue('Cardboard'));
    expect(sheet.rows[1][3]!.value, const DoubleCellValue(87.5));
  });
}
