import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';

import '../models/scanned_item.dart';

class ScanRecord {
  const ScanRecord(this.item, this.scannedAt);

  final ScannedItem item;
  final DateTime scannedAt;
}

class ScanProvider extends ChangeNotifier {
  final _picker = ImagePicker();
  final _records = <String, List<ScanRecord>>{};

  String _selectedMode = 'Auto';
  String get selectedMode => _selectedMode;
  ScannedItem? _scannedItem;
  ScannedItem? get scannedItem => _scannedItem;
  File? _imageFile;
  File? get imageFile => _imageFile;
  String? _error;
  String? get error => _error;
  bool _isScanning = false;
  bool get isScanning => _isScanning;

  final List<String> modes = ['Auto', 'Bottles', 'Cartons', 'Cans'];

  List<ScanRecord> recordsFor(String accountId) =>
      List.unmodifiable(_records[accountId] ?? const <ScanRecord>[]);

  void setMode(String mode) {
    _selectedMode = mode;
    notifyListeners();
  }

  Future<bool> scanItem({
    ImageSource source = ImageSource.camera,
    String accountId = '',
  }) async {
    if (_isScanning) return false;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      _error = 'Open ReGain on an Android phone or iPhone to scan with ML Kit.';
      notifyListeners();
      return false;
    }

    _isScanning = true;
    _error = null;
    notifyListeners();
    try {
      final photo = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo == null) return false;
      return await _process(photo, accountId);
    } on PlatformException catch (error) {
      _error = switch (error.code) {
        'camera_access_denied' ||
        'camera_access_restricted' =>
          'Allow camera access in your device settings, then try again.',
        'photo_access_denied' ||
        'photo_access_restricted' =>
          'Allow photo access in your device settings, then try again.',
        'no_available_camera' => 'No camera is available on this device.',
        _ => 'Could not scan this photo. Try taking another one.',
      };
      return false;
    } catch (_) {
      _error = 'Could not scan this photo. Try taking another one.';
      return false;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<bool> _process(XFile photo, String accountId) async {
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: .5),
    );
    try {
      final labels =
          await labeler.processImage(InputImage.fromFilePath(photo.path));
      labels.sort((left, right) => right.confidence.compareTo(left.confidence));
      final item = _buildItem(labels);
      _scannedItem = item;
      _imageFile = File(photo.path);
      _records.putIfAbsent(accountId, () => []).insert(
            0,
            ScanRecord(item, DateTime.now()),
          );
      return true;
    } finally {
      await labeler.close();
    }
  }

  ScannedItem _buildItem(List<ImageLabel> labels) {
    for (final label in labels) {
      final name = label.label.toLowerCase();
      final match = switch (name) {
        'plastic' || 'plastic bottle' => (
            'Plastic item',
            'Possible plastic',
            'Check the resin code and local collection rules.'
          ),
        'metal' || 'tin can' || 'aluminum can' || 'aluminium can' => (
            'Metal item',
            'Possible metal',
            'Empty and rinse food or drink containers.'
          ),
        'paper' || 'cardboard' || 'carton' => (
            'Paper / Carton',
            'Possible paper fiber',
            'Keep paper clean and dry.'
          ),
        'glass bottle' || 'glass jar' => (
            'Glass container',
            'Possible glass',
            'Check whether the collection point accepts glass.'
          ),
        _ => null,
      };
      if (match != null) {
        return ScannedItem(
          name: match.$1,
          plasticType: match.$2,
          resinCode: '',
          confidence: label.confidence * 100,
          detectedLabel: label.label,
          greenPoints: 0,
          co2Offset: 0,
          funFact:
              'Suggested from the photo. Check the material before recycling.',
          prepSteps: ['Check the material|${match.$3}'],
          nearbyPoint: 'Find a recycling point',
          nearbyDistance: '',
        );
      }
    }
    final label = labels.isEmpty ? null : labels.first;
    return ScannedItem(
      name: label?.label ?? 'Unknown item',
      plasticType: 'Material unconfirmed',
      resinCode: '',
      confidence: (label?.confidence ?? 0) * 100,
      detectedLabel: label?.label ?? '',
      greenPoints: 0,
      co2Offset: 0,
      funFact:
          'The photo label does not identify a recyclable material. Check the packaging for a material or resin mark.',
      prepSteps: const [],
      nearbyPoint: 'Find a recycling point',
      nearbyDistance: '',
      isRecyclable: false,
    );
  }

  void clearScan() {
    if (_isScanning) return;
    _scannedItem = null;
    _imageFile = null;
    _error = null;
    notifyListeners();
  }
}
