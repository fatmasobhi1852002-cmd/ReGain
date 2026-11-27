import 'package:flutter/material.dart';

import '../models/scanned_item.dart';

class ScanProvider extends ChangeNotifier {
  
  String _selectedMode = 'Auto';
  String get selectedMode => _selectedMode;

  
  bool _isFlashOn = false;
  bool get isFlashOn => _isFlashOn;

  
  bool _isAutoScan = true;
  bool get isAutoScan => _isAutoScan;

  
  ScannedItem? _scannedItem;
  ScannedItem? get scannedItem => _scannedItem;

  
  bool _isScanning = false;
  bool get isScanning => _isScanning;

  
  final List<String> modes = ['Auto', 'Bottles', 'Cartons', 'Cans'];

  
  void setMode(String mode) {
    _selectedMode = mode;
    notifyListeners();
  }

  
  void toggleFlash() {
    _isFlashOn = !_isFlashOn;
    notifyListeners();
  }

  
  void toggleAutoScan() {
    _isAutoScan = !_isAutoScan;
    notifyListeners();
  }

  
  Future<void> scanItem() async {
    _isScanning = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _scannedItem = const ScannedItem(
      name: 'Plastic Water Bottle',
      plasticType: 'PET (Polyethylene Terephthalate)',
      resinCode: '01',
      confidence: 98,
      greenPoints: 25,
      co2Offset: 0.18,
      funFact: 'Recycling this 1 bottle conserves enough clean energy to power a 60W LED lamp for over 6 hours straight.',
      prepSteps: [
        'Rinse empty container|Remove remaining liquid residues to prevent lot contamination.',
        'Remove cap & compress|Crush down firmly to save 75% volume in sorting bin.',
      ],
      nearbyPoint: 'Maple St. Smart ReBin',
      nearbyDistance: '0.3 mi away',
    );

    _isScanning = false;
    notifyListeners();
  }

  
  void clearScan() {
    _scannedItem = null;
    _isScanning = false;
    notifyListeners();
  }
}
