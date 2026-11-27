import 'package:flutter/material.dart';

import '../constants/map_colors.dart';

class GreenHubDetailsScreen extends StatefulWidget {
  const GreenHubDetailsScreen({super.key});

  @override
  State<GreenHubDetailsScreen> createState() => _GreenHubDetailsScreenState();
}

class _GreenHubDetailsScreenState extends State<GreenHubDetailsScreen> {
  bool _isFavorite = false;
  bool _isCheckedIn = false;

  static const _hub = _GreenHubDemoData();
  static const _perks = [
    'Instant Coin Credit',
    'Digital Scale',
    'Bike Parking',
    'Free Seed Packets',
  ];
  static const _materials = [
    _MaterialInfo(
      name: 'Plastic Bottles',
      description: 'PET / HDPE #1–2',
      icon: Icons.recycling_rounded,
      color: MapColors.primaryGreen,
    ),
    _MaterialInfo(
      name: 'Aluminum Cans',
      description: 'Soda & tins',
      icon: Icons.battery_3_bar_rounded,
      color: MapColors.primaryGreen,
    ),
    _MaterialInfo(
      name: 'Cardboard',
      description: 'Clean & flattened',
      icon: Icons.inventory_2_outlined,
      color: MapColors.primaryGreen,
    ),
    _MaterialInfo(
      name: 'Glass Jars',
      description: 'Rinsed bottles',
      icon: Icons.wine_bar_outlined,
      color: MapColors.primaryGreen,
    ),
    _MaterialInfo(
      name: 'Small Electronics',
      description: 'Phones, chargers, alkaline batteries',
      icon: Icons.devices_outlined,
      color: MapColors.softGreen,
      highlight: 'High Yield',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _HubColors.mint,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [_buildHubIllustration(), _buildDetailsContent()],
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            _iconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 8),
            Container(
              width: 30,
              height: 26,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Image.asset(
                'assets/Regain Eco Renewal Logo.png',
                fit: BoxFit.contain,
                semanticLabel: 'ReGain logo',
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'Item Details',
              style: TextStyle(
                color: _HubColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            _iconButton(
              icon: Icons.qr_code_2_rounded,
              tooltip: 'Check-in information',
              onPressed: _showCheckInHelp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHubIllustration() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AspectRatio(
        aspectRatio: 1.52,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(3),
            bottom: Radius.circular(10),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: _HubIllustrationPainter()),
              Positioned(
                left: 10,
                top: 10,
                child: _imageControl(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: _imageControl(
                  icon: _isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: _isFavorite ? 'Remove favorite' : 'Add favorite',
                  iconColor: _HubColors.green,
                  onPressed: () => setState(() => _isFavorite = !_isFavorite),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: MapColors.primaryGreen.withAlpha(230),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 11,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'VERIFIED · DEMO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Positioned(
                right: 7,
                bottom: 5,
                child: Text(
                  'Illustrative scene',
                  style: TextStyle(
                    color: MapColors.white90,
                    fontSize: 7,
                    shadows: [
                      Shadow(color: MapColors.darkGreen, blurRadius: 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageControl({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color iconColor = _HubColors.text,
  }) {
    return Material(
      color: Colors.white.withAlpha(238),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        icon: Icon(icon, size: 17, color: iconColor),
      ),
    );
  }

  Widget _buildDetailsContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHubHeading(),
          const SizedBox(height: 10),
          _buildCommunityGoal(),
          const SizedBox(height: 12),
          _buildContactDetails(),
          const SizedBox(height: 13),
          _buildFacilityPerks(),
          const SizedBox(height: 13),
          _buildAcceptedMaterials(),
          const SizedBox(height: 12),
          _buildCheckInCard(),
        ],
      ),
    );
  }

  Widget _buildHubHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _hub.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _HubColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: MapColors.lightGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.monetization_on, size: 10, color: _HubColors.gold),
                  SizedBox(width: 3),
                  Text(
                    '2× Coins · demo',
                    style: TextStyle(
                      color: _HubColors.text,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          runSpacing: 3,
          children: [
            const Icon(Icons.circle, size: 6, color: _HubColors.green),
            const Text(
              'Open Now',
              style: TextStyle(
                color: _HubColors.green,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Text(
              'until 7:00 PM · demo',
              style: TextStyle(color: _HubColors.muted, fontSize: 8),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.star_rounded, size: 12, color: _HubColors.gold),
            Text(
              '${_hub.rating} (${_hub.reviewCount} demo reviews)',
              style: const TextStyle(
                color: _HubColors.text,
                fontSize: 8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCommunityGoal() {
    final progress = _hub.weeklyKilograms / _hub.weeklyGoalKilograms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: _HubColors.paleMint,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: _HubColors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Community Goal · demo',
                  style: TextStyle(
                    color: _HubColors.text,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_hub.weeklyKilograms} kg recycled of ${_hub.weeklyGoalKilograms} kg',
                  style: const TextStyle(color: _HubColors.muted, fontSize: 7),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 25,
            width: 25,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2,
                  backgroundColor: MapColors.lightGreen,
                  valueColor: const AlwaysStoppedAnimation(_HubColors.green),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: _HubColors.green,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetails() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: _HubColors.paleMint,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          _infoRow(
            icon: Icons.place_outlined,
            title: _hub.address,
            subtitle: '${_hub.distance} · estimated demo travel time',
          ),
          const Divider(height: 1, color: MapColors.borderGray),
          _infoRow(
            icon: Icons.access_time_rounded,
            title: _hub.weekdayHours,
            subtitle: _hub.sundayHours,
            subtitleColor: _HubColors.muted,
          ),
          const Divider(height: 1, color: MapColors.borderGray),
          _infoRow(
            icon: Icons.call_outlined,
            title: _hub.phoneNumber ?? 'No phone number configured',
            subtitle: 'Phone unavailable for this demo hub',
            onTap: _callHub,
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    Color subtitleColor = _HubColors.green,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: _HubColors.green, size: 14),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _HubColors.text,
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: subtitleColor, fontSize: 7),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacilityPerks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('FACILITY PERKS'),
        const SizedBox(height: 5),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (var index = 0; index < _perks.length; index++)
              _perkChip(_perks[index], index),
          ],
        ),
      ],
    );
  }

  Widget _perkChip(String label, int index) {
    const icons = [
      Icons.monetization_on_outlined,
      Icons.scale_outlined,
      Icons.pedal_bike_outlined,
      Icons.spa_outlined,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: _HubColors.paleMint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icons[index], color: _HubColors.green, size: 10),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: _HubColors.text,
              fontSize: 7,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptedMaterials() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _sectionLabel('ACCEPTED MATERIALS · DEMO')),
            const Text(
              '5 Stream Sorting',
              style: TextStyle(
                color: _HubColors.green,
                fontSize: 7,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 5) / 2;
            return Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (var i = 0; i < _materials.length; i++)
                  SizedBox(
                    width: i == _materials.length - 1
                        ? constraints.maxWidth
                        : itemWidth,
                    child: _materialCard(_materials[i]),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _materialCard(_MaterialInfo material) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: _HubColors.paleMint,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            height: 27,
            width: 27,
            decoration: BoxDecoration(
              color: material.highlight == null
                  ? MapColors.lightGreen
                  : MapColors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(material.icon, color: material.color, size: 15),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        material.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _HubColors.text,
                          fontSize: 7,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (material.highlight != null) ...[
                      const SizedBox(width: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: MapColors.mutedGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          material.highlight!,
                          style: const TextStyle(
                            color: _HubColors.text,
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  material.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _HubColors.muted, fontSize: 6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckInCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: _HubColors.paleMint,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isCheckedIn
                      ? 'Demo check-in complete'
                      : 'Arrived at the kiosk?',
                  style: const TextStyle(
                    color: _HubColors.text,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isCheckedIn
                      ? 'Saved locally on this device only'
                      : 'Scan the kiosk QR code to begin',
                  style: const TextStyle(color: _HubColors.muted, fontSize: 7),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _isCheckedIn ? null : _checkIn,
            icon: Icon(
              _isCheckedIn ? Icons.check_rounded : Icons.qr_code_scanner,
              size: 11,
            ),
            label: Text(
              _isCheckedIn ? 'Checked In' : 'Check In',
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _HubColors.green,
              side: const BorderSide(color: MapColors.borderGray),
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _HubColors.text,
        fontSize: 8,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.35,
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: MapColors.darkShadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Material(
              color: _HubColors.paleMint,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Call hub',
                onPressed: _callHub,
                icon: const Icon(
                  Icons.call_rounded,
                  color: _HubColors.green,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: FilledButton.icon(
                onPressed: _getDirections,
                icon: const Icon(Icons.directions_rounded, size: 15),
                label: const Text(
                  'Get Directions',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _HubColors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(38),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: _HubColors.text, size: 19),
    );
  }

  void _callHub() {
    final phoneNumber = _hub.phoneNumber;
    if (phoneNumber == null || phoneNumber.isEmpty) {
      _showMessage('Calling is unavailable: no phone number is configured.');
      return;
    }
    _showMessage('Call $phoneNumber');
  }

  void _getDirections() {
    if (_hub.latitude == null || _hub.longitude == null) {
      _showMessage('Directions are unavailable for this demo location.');
      return;
    }
    _showMessage('Directions are not configured for this demo screen.');
  }

  void _checkIn() {
    setState(() => _isCheckedIn = true);
    _showMessage('Demo check-in saved locally. No backend was contacted.');
  }

  void _showCheckInHelp() {
    _showMessage('Check-in is a local demo only; no QR scanner is connected.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 72),
          content: Text(message),
        ),
      );
  }
}

class _GreenHubDemoData {
  const _GreenHubDemoData();

  final String name = 'Green Hub Central';
  final String address = '14 Oak Avenue, Metro Eco District · demo';
  final String distance = '2.5 km away';
  final String weekdayHours = 'Mon–Sat: 08:00 AM – 07:00 PM · demo';
  final String sundayHours = 'Sunday: Closed · demo schedule';
  final double rating = 4.9;
  final int reviewCount = 128;
  final int weeklyKilograms = 840;
  final int weeklyGoalKilograms = 1000;
  final String? phoneNumber = null;
  final double? latitude = null;
  final double? longitude = null;
}

class _MaterialInfo {
  const _MaterialInfo({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    this.highlight,
  });

  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String? highlight;
}

class _HubColors {
  static const mint = MapColors.lightGreen;
  static const paleMint = MapColors.lightGreen;
  static const green = MapColors.primaryGreen;
  static const text = MapColors.darkText;
  static const muted = MapColors.grayText;
  static const gold = MapColors.mutedGreen;
}

class _HubIllustrationPainter extends CustomPainter {
  const _HubIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9DBBB4), Color(0xFFD8D5B3)],
        ).createShader(bounds),
    );
    _drawSunlight(canvas, size);
    _drawBuilding(canvas, size);
    _drawPlants(canvas, size);
    _drawForeground(canvas, size);
  }

  void _drawSunlight(Canvas canvas, Size size) {
    final sunPaint = Paint()..color = const Color(0xFFFFE7AE).withAlpha(150);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.16),
      28,
      sunPaint,
    );

    final distantTreePaint = Paint()..color = const Color(0xFF456C4C);
    for (var i = 0; i < 7; i++) {
      final x = size.width * (0.03 + i * 0.14);
      canvas.drawCircle(
        Offset(x, size.height * (0.23 + (i.isEven ? 0 : 0.06))),
        size.width * 0.07,
        distantTreePaint,
      );
    }
  }

  void _drawBuilding(Canvas canvas, Size size) {
    final left = size.width * 0.1;
    final top = size.height * 0.35;
    final width = size.width * 0.8;
    final height = size.height * 0.57;

    final roof = Path()
      ..moveTo(left - 8, top + 8)
      ..lineTo(left + width * 0.2, top - size.height * 0.19)
      ..lineTo(left + width + 10, top - size.height * 0.08)
      ..lineTo(left + width + 4, top + 16)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF364E4A));

    canvas.drawRect(
      Rect.fromLTWH(left, top, width, height),
      Paint()..color = const Color(0xFFC7A477),
    );
    canvas.drawRect(
      Rect.fromLTWH(left + 6, top + 10, width - 12, height - 12),
      Paint()..color = const Color(0xFF765F45),
    );

    final windowPaint = Paint()..color = const Color(0xFF9EC5BD);
    final windowShade = Paint()..color = const Color(0xFF526D61);
    for (var i = 0; i < 4; i++) {
      final x = left + 14 + i * (width - 34) / 4;
      final window = Rect.fromLTWH(
        x,
        top + height * 0.35,
        width * 0.17,
        height * 0.47,
      );
      canvas.drawRect(window, windowShade);
      canvas.drawRect(window.deflate(3), windowPaint);
      canvas.drawLine(
        Offset(window.center.dx, window.top),
        Offset(window.center.dx, window.bottom),
        Paint()
          ..color = Colors.white.withAlpha(180)
          ..strokeWidth = 1.2,
      );
    }

    final sign = Rect.fromLTWH(
      left + width * 0.34,
      top + 12,
      width * 0.34,
      height * 0.23,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(sign, const Radius.circular(4)),
      Paint()..color = const Color(0xFF075638),
    );
    _drawText(
      canvas,
      'GREEN HUB',
      Offset(sign.left + 5, sign.top + 5),
      fontSize: size.width * 0.035,
      color: Colors.white,
      weight: FontWeight.w700,
    );
    _drawText(
      canvas,
      'CENTRAL',
      Offset(sign.left + sign.width * 0.25, sign.top + sign.height * 0.52),
      fontSize: size.width * 0.026,
      color: const Color(0xFFD8F1D8),
      weight: FontWeight.w600,
    );

    final door = Rect.fromLTWH(
      left + width * 0.42,
      top + height * 0.52,
      width * 0.19,
      height * 0.45,
    );
    canvas.drawRect(door, Paint()..color = const Color(0xFF435B4B));
    canvas.drawRect(door.deflate(3), Paint()..color = const Color(0xFF9BC2B6));
    canvas.drawLine(
      Offset(door.center.dx, door.top),
      Offset(door.center.dx, door.bottom),
      Paint()
        ..color = const Color(0xFF526B5D)
        ..strokeWidth = 2,
    );
  }

  void _drawPlants(Canvas canvas, Size size) {
    final potPaint = Paint()..color = const Color(0xFF9B6844);
    final leafPaints = [
      Paint()..color = const Color(0xFF34764B),
      Paint()..color = const Color(0xFF57934E),
      Paint()..color = const Color(0xFF7AAA55),
    ];
    final ground = size.height * 0.91;
    for (final x in [size.width * 0.08, size.width * 0.91]) {
      canvas.drawRect(Rect.fromLTWH(x - 9, ground - 15, 18, 19), potPaint);
      for (var i = 0; i < 5; i++) {
        final direction = i - 2;
        final start = Offset(x, ground - 12);
        final end = Offset(x + direction * 5, ground - 30 - (i.isEven ? 8 : 0));
        canvas.drawLine(
          start,
          end,
          Paint()
            ..color = const Color(0xFF416C3B)
            ..strokeWidth = 2,
        );
        canvas.drawOval(
          Rect.fromCenter(center: end, width: 9, height: 5),
          leafPaints[i % leafPaints.length],
        );
      }
    }
    final vinePaint = Paint()
      ..color = const Color(0xFF39784A)
      ..strokeWidth = 4;
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.12 + i * 0.045);
      canvas.drawLine(
        Offset(x, size.height * 0.19),
        Offset(x + 9, size.height * 0.45),
        vinePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - 2, size.height * (0.27 + i * 0.012)),
          width: 12,
          height: 5,
        ),
        leafPaints[i % leafPaints.length],
      );
    }
  }

  void _drawForeground(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.92, size.width, size.height * 0.08),
      Paint()..color = const Color(0xFF7E8068),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.92, size.width, 3),
      Paint()..color = const Color(0xFFE1D6BA),
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double fontSize,
    required Color color,
    required FontWeight weight,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _HubIllustrationPainter oldDelegate) => false;
}
