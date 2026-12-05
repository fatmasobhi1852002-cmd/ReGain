import 'dart:io';

import 'package:excel/excel.dart';
import 'package:share_plus/share_plus.dart';

import '../provider/scan_provider.dart';

Future<XFile> createScanWorkbook(List<ScanRecord> records) async {
  final workbook = Excel.createExcel();
  workbook.rename('Sheet1', 'Recycling scans');
  final sheet = workbook['Recycling scans'];
  sheet.appendRow([
    TextCellValue('Scanned at (UTC)'),
    TextCellValue('Item'),
    TextCellValue('ML Kit label'),
    TextCellValue('Label confidence (%)'),
    TextCellValue('Suggested material'),
    TextCellValue('Review status'),
  ]);
  for (final record in records) {
    final item = record.item;
    sheet.appendRow([
      TextCellValue(record.scannedAt.toUtc().toIso8601String()),
      TextCellValue(item.name),
      TextCellValue(item.detectedLabel),
      item.detectedLabel.isEmpty ? null : DoubleCellValue(item.confidence),
      TextCellValue(item.plasticType),
      TextCellValue(item.isRecyclable ? 'Check material' : 'Unconfirmed'),
    ]);
  }
  final bytes = workbook.encode();
  if (bytes == null) throw StateError('Could not create Excel workbook');
  final directory = await Directory.systemTemp.createTemp('regain-scans-');
  final file = File(
      '${directory.path}${Platform.pathSeparator}ReGain-Recycling-Scans.xlsx');
  await file.writeAsBytes(bytes);
  return XFile(
    file.path,
    mimeType:
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
}
