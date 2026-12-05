import 'dart:math' as math;
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/browser_scan.dart';
import '../data/scan_workbook.dart';
import 'item_details_screen.dart';
import '../theme/scan_colors.dart';
import '../provider/scan_provider.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lineController;
  bool _exporting = false;
  final _webPicker = ImagePicker();
  Uint8List? _webPhoto;
  bool _webCapturing = false;
  String _webStatus = 'Capture a photo to identify the item';

  @override
  void initState() {
    super.initState();

    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _lineController.dispose();
    super.dispose();
  }


  Future<void> _scan(
    BuildContext context,
    ScanProvider provider,
    ImageSource source,
  ) async {
    if (kIsWeb) {
      await _captureWebPhoto(source);
      return;
    }
    if (provider.isScanning) return;

    final accountId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final ok = await provider.scanItem(source: source, accountId: accountId);
    if (!context.mounted) return;

    if (ok) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ItemDetailsScreen()),
      );
    } else if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    }
  }

  Future<void> _captureWebPhoto(ImageSource source) async {
    if (_webCapturing) return;
    setState(() => _webCapturing = true);
    try {
      final photo = await _webPicker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _webPhoto = bytes;
        _webStatus = 'Analyzing photo…';
      });
      try {
        final result = await classifyBrowserPhoto(bytes);
        if (!mounted) return;
        setState(() {
          if (result == null) {
            _webStatus = 'No clear item detected. Try a closer photo with a plain background.';
          } else {
            final label = result.label;
            final title = label[0].toUpperCase() + label.substring(1);
            final score = (result.confidence * 100).round();
            _webStatus = '$title · $score% confidence\nCheck the packaging to confirm its material.';
          }
        });
      } catch (_) {
        if (mounted) {
          setState(() => _webStatus = 'Could not finish analysis. Check your connection and try again.');
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not capture the photo. Check browser access and try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _webCapturing = false);
    }
  }

  Future<void> _exportScans(ScanProvider provider) async {
    if (_exporting) return;
    final accountId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final records = provider.recordsFor(accountId);
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scan an item before exporting Excel.')),
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      final file = await createScanWorkbook(records);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await Share.shareXFiles(
        [file],
        subject: 'ReGain recycling scans',
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not export the Excel workbook.')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScanProvider>();
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ScanColors.darkBgBottom,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ScanColors.darkBgTop, ScanColors.darkBgBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildTopBar(context, provider),
              const SizedBox(height: 14),
              _buildAlignHint(),
              const SizedBox(height: 12),
              if (kIsWeb)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _webStatus,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                _buildResultLabel(width, provider),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final frameWidth = math.min(
                        width * 0.70,
                        constraints.maxHeight / 1.25,
                      );
                      return _buildScanFrame(frameWidth, provider);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildAutoScanText(provider),
              const SizedBox(height: 20),
              _buildControls(context, provider),
              const SizedBox(height: 18),
              _buildModeSelector(provider),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ScanProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleButton(
            icon: Icons.close,
            onTap: () => Navigator.maybePop(context),
          ),
          const Text(
            'Scan Your Item',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 46),
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildAlignHint() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 4, backgroundColor: ScanColors.neonGreen),
          SizedBox(width: 8),
          Text(
            'ALIGN RECYCLABLE ITEM WITHIN THE FRAME',
            style: TextStyle(
              color: ScanColors.neonGreen,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildResultLabel(double width, ScanProvider provider) {
    final item = provider.scannedItem;

    return Container(
      width: width * 0.82,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF8EE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: item == null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 6,
                    backgroundColor: ScanColors.textGrey,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    provider.isScanning ? 'Analyzing...' : 'Ready to scan',
                    style: const TextStyle(
                      color: ScanColors.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 6,
                    backgroundColor: item.isRecyclable
                        ? ScanColors.primary
                        : ScanColors.textGrey,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: ScanColors.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.resinCode != '—') ...[
                    const SizedBox(width: 4),
                    Text(
                      '(PET ${item.resinCode.replaceFirst(RegExp(r'^0'), '')})',
                      style: const TextStyle(
                        color: ScanColors.textGrey,
                        fontSize: 15,
                      ),
                    ),
                  ],
                  const SizedBox(width: 14),
                  Text(
                    '${item.confidence.toStringAsFixed(0)}% label confidence',
                    style: const TextStyle(
                      color: ScanColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildScanFrame(double frameWidth, ScanProvider provider) {
    final frameHeight = frameWidth * 1.25;
    final item = provider.scannedItem;

    return Container(
      width: frameWidth,
      height: frameHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9DB5AD), Color(0xFFBFD3CB)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            
            Positioned.fill(
              child: _webPhoto != null
                  ? Image.memory(_webPhoto!, fit: BoxFit.cover)
                  : provider.imageFile != null
                  ? Image.file(provider.imageFile!, fit: BoxFit.cover)
                  : Center(
                      child: Icon(
                        Icons.water_drop_outlined,
                        size: frameWidth * 0.45,
                        color: Colors.white.withOpacity(0.55),
                      ),
                    ),
            ),
            AnimatedBuilder(
              animation: _lineController,
              builder: (context, child) {
                return Positioned(
                  top: 30 + (frameHeight - 100) * _lineController.value,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: ScanColors.neonGreen,
                      boxShadow: [
                        BoxShadow(
                          color: ScanColors.neonGreen.withOpacity(0.8),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned.fill(child: CustomPaint(painter: _CornersPainter())),
            if (item != null && item.greenPoints > 0)
              Positioned(
                right: 12,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ScanColors.textDark.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.recycling,
                        color: ScanColors.neonGreen,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '+${item.greenPoints} Eco-Pts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoScanText(ScanProvider provider) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.eco_outlined, color: ScanColors.neonGreen, size: 18),
        const SizedBox(width: 6),
        Text(
          provider.isScanning
              ? 'Processing photo…'
              : 'Tap the camera to capture an item',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, ScanProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _sideButton(
            icon: Icons.photo_library_outlined,
            label: 'Library',
            onTap: () => _scan(context, provider, ImageSource.gallery),
          ),
          _cameraButton(context, provider),
          if (kIsWeb)
            const SizedBox(width: 52)
          else
            _sideButton(
              icon: Icons.table_view_outlined,
              label: _exporting ? 'Exporting…' : 'Excel',
              onTap: () => _exportScans(provider),
            ),
        ],
      ),
    );
  }

  Widget _sideButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _cameraButton(BuildContext context, ScanProvider provider) {
    return GestureDetector(
      onTap: () => _scan(context, provider, ImageSource.camera),
      child: Container(
        width: 84,
        height: 84,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF3FB874), width: 3),
          boxShadow: [
            BoxShadow(
              color: ScanColors.neonGreen.withOpacity(0.35),
              blurRadius: 16,
            ),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: provider.isScanning
              ? const Padding(
                  padding: EdgeInsets.all(22),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: ScanColors.primary,
                  ),
                )
              : const Icon(
                  Icons.photo_camera_outlined,
                  color: ScanColors.primary,
                  size: 32,
                ),
        ),
      ),
    );
  }

  Widget _buildModeSelector(ScanProvider provider) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: provider.modes.map((mode) {
          final selected = provider.selectedMode == mode;
          return GestureDetector(
            onTap: () => provider.setMode(mode),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF0B7A42) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                mode,
                style: TextStyle(
                  color: selected ? ScanColors.neonGreen : Colors.white70,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ScanColors.neonGreen
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const inset = 12.0;
    const len = 34.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(
      Path()
        ..moveTo(inset, inset + len)
        ..lineTo(inset, inset)
        ..lineTo(inset + len, inset),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(w - inset - len, inset)
        ..lineTo(w - inset, inset)
        ..lineTo(w - inset, inset + len),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(inset, h - inset - len)
        ..lineTo(inset, h - inset)
        ..lineTo(inset + len, h - inset),
      paint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(w - inset - len, h - inset)
        ..lineTo(w - inset, h - inset)
        ..lineTo(w - inset, h - inset - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
