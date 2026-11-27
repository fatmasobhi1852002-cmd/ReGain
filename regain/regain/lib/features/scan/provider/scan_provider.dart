import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';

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

  File? _imageFile;
  File? get imageFile => _imageFile;

  String? _error;
  String? get error => _error;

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

  /// يرجّع true لو الـ scan نجح (عشان نفتح شاشة التفاصيل).
  Future<bool> scanItem({ImageSource source = ImageSource.camera}) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return false; // المستخدم لغى

      _isScanning = true;
      _error = null;
      _imageFile = File(picked.path);
      notifyListeners();

      final labeler = ImageLabeler(
        options: ImageLabelerOptions(confidenceThreshold: 0.5),
      );
      final labels =
          await labeler.processImage(InputImage.fromFilePath(picked.path));
      await labeler.close();

      _scannedItem = _buildItem(labels);
      return true;
    } catch (e) {
      _error = 'Scan failed, please try again.';
      return false;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  ScannedItem _buildItem(List<ImageLabel> labels) {
    final names = labels.map((l) => l.label.toLowerCase()).toList();
    final best = labels.isEmpty
        ? 0.0
        : labels.map((l) => l.confidence).reduce((a, b) => a > b ? a : b);
    final confidence = (best * 100).roundToDouble();

    bool has(List<String> keys) =>
        names.any((n) => keys.any((k) => n.contains(k)));

    if (has(['bottle', 'plastic'])) {
      return ScannedItem(
        name: 'Plastic Bottle',
        plasticType: 'PET (Polyethylene Terephthalate)',
        resinCode: '01',
        confidence: confidence,
        greenPoints: 25,
        co2Offset: 0.18,
        funFact: 'Recycling one plastic bottle saves enough energy to power a 60W bulb for hours.',
        prepSteps: const [
          'Rinse empty container|Remove leftover liquid to prevent contamination.',
          'Remove cap & compress|Crush it to save space in the bin.',
        ],
        nearbyPoint: 'Nearest recycling bin',
        nearbyDistance: '—',
      );
    }
    if (has(['can', 'tin', 'aluminum', 'metal'])) {
      return ScannedItem(
        name: 'Metal Can',
        plasticType: 'Aluminum / Steel',
        resinCode: '—',
        confidence: confidence,
        greenPoints: 30,
        co2Offset: 0.25,
        funFact: 'Aluminum can be recycled endlessly without losing quality.',
        prepSteps: const [
          'Rinse the can|Remove food or drink residue.',
          'Crush if possible|Saves space during collection.',
        ],
        nearbyPoint: 'Nearest recycling bin',
        nearbyDistance: '—',
      );
    }
    if (has(['paper', 'cardboard', 'carton', 'box'])) {
      return ScannedItem(
        name: 'Paper / Carton',
        plasticType: 'Paper fiber',
        resinCode: '—',
        confidence: confidence,
        greenPoints: 15,
        co2Offset: 0.10,
        funFact: 'Recycling paper reduces the need for new trees and saves water.',
        prepSteps: const [
          'Keep it dry|Wet paper is harder to recycle.',
          'Flatten the box|Saves space in the bin.',
        ],
        nearbyPoint: 'Nearest recycling bin',
        nearbyDistance: '—',
      );
    }
    return ScannedItem(
      name: names.isEmpty ? 'Unknown item' : labels.first.label,
      plasticType: 'Unknown',
      resinCode: '—',
      confidence: confidence,
      greenPoints: 0,
      co2Offset: 0,
      funFact: 'We could not recognize this as a recyclable item.',
      prepSteps: const [],
      nearbyPoint: '—',
      nearbyDistance: '—',
      isRecyclable: false,
    );
  }

  void clearScan() {
    _scannedItem = null;
    _imageFile = null;
    _error = null;
    _isScanning = false;
    notifyListeners();
  }
}

