import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../../../core/providers/nav_provider.dart';
import 'drop_off_points_screen.dart';
import 'environmental_impact_screen.dart';
import '../constants/map_colors.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/drop_off_info_card.dart';
import '../widgets/map_marker.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const List<String> _categories = [
    'BioPoint',
    'Plastics',
    'Glass',
    'Electronics',
  ];

  static const List<_MapLocation> _demoLocations = [
    _MapLocation(
      name: 'BioPoint',
      type: MarkerType.bioPoint,
      category: 'BioPoint',
      x: 0.08,
      y: 0.06,
    ),
    _MapLocation(
      name: 'Green Hub Central',
      label: 'Green Hub',
      type: MarkerType.greenHub,
      category: 'BioPoint',
      x: 0.28,
      y: 0.12,
    ),
    _MapLocation(
      name: 'EcoCollect',
      label: 'EcoCollect',
      type: MarkerType.ecoCollect,
      category: 'Plastics',
      x: 0.68,
      y: 0.02,
    ),
    _MapLocation(
      name: 'Smart Bin',
      label: 'Smart Bin',
      type: MarkerType.smartBin,
      category: 'Glass',
      x: 0.72,
      y: 0.64,
    ),
  ];

  final _searchController = TextEditingController();
  final _transformationController = TransformationController();
  int? _selectedCategoryIndex;
  _MapLocation? _selectedLocation = _demoLocations[1];
  String _searchQuery = '';
  Size _mapSize = Size.zero;

  List<_MapLocation> get _visibleLocations {
    final query = _searchQuery.trim().toLowerCase();
    return _demoLocations.where((location) {
      final matchesCategory =
          _selectedCategoryIndex == null ||
          location.category == _categories[_selectedCategoryIndex!];
      final matchesQuery =
          query.isEmpty ||
          location.name.toLowerCase().contains(query) ||
          location.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MapColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildAppBar(),
            const SizedBox(height: 6),
            _buildSearchRow(),
            const SizedBox(height: 10),
            CategoryFilterChips(
              categories: _categories,
              selectedIndex: _selectedCategoryIndex ?? -1,
              onSelected: (index) {
                setState(() {
                  _selectedCategoryIndex = index;
                  _selectFirstVisibleLocation();
                });
              },
            ),
            const SizedBox(height: 4),
            Expanded(child: _buildMapArea()),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: MapColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.asset(
              'assets/Regain Eco Renewal Logo.png',
              fit: BoxFit.contain,
              semanticLabel: 'ReGain logo',
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ReGain', style: MapTextStyles.appBarTitle),
              Text('Map', style: MapTextStyles.appBarSubtitle),
            ],
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _showMessage('No new notifications.'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: MapColors.darkText,
              size: 24,
            ),
          ),
          IconButton(
            tooltip: 'Map options',
            onPressed: _showMapOptions,
            icon: const Icon(
              Icons.grid_view_rounded,
              color: MapColors.darkText,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _outlinedCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            iconSize: 18,
            tooltip: 'Back',
            onTap: () => context.read<NavProvider>().setIndex(0),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: MapColors.lightGray,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: MapColors.grayText, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                          _selectFirstVisibleLocation();
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: 'Search drop-off points...',
                        hintStyle: MapTextStyles.searchHint,
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                      style: MapTextStyles.searchHint.copyWith(
                        color: MapColors.darkText,
                      ),
                      textInputAction: TextInputAction.search,
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear search',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _selectFirstVisibleLocation();
                        });
                      },
                      icon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          _outlinedCircleButton(
            icon: Icons.tune_rounded,
            size: 40,
            iconSize: 18,
            tooltip: 'Filter locations',
            onTap: _showFilters,
          ),
        ],
      ),
    );
  }

  Widget _buildMapArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        _mapSize = Size(constraints.maxWidth, constraints.maxHeight);
        final visible = _visibleLocations;

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 0.7,
                maxScale: 4,
                boundaryMargin: const EdgeInsets.all(240),
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _MockMapPainter()),
                      ),
                      for (final location in visible)
                        Positioned(
                          left: constraints.maxWidth * location.x,
                          top: constraints.maxHeight * location.y,
                          child: _buildLocationMarker(location),
                        ),
                      Positioned(
                        left: constraints.maxWidth * 0.28,
                        top: constraints.maxHeight * 0.42,
                        child: _buildExampleUserMarker(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: constraints.maxHeight * 0.06,
              child: _buildMapControls(),
            ),
            Positioned(
              right: 12,
              top: constraints.maxHeight * 0.44,
              child: _buildSpotsBadge(visible.length),
            ),
            if (visible.isEmpty)
              Positioned(
                top: 12,
                left: 16,
                right: 68,
                child: _emptySearchResult(),
              ),
            if (_selectedLocation != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: DropOffInfoCard(
                  title: _selectedLocation!.name,
                  distance: 'No verified distance',
                  statusLabel: 'Demo data',
                  acceptedMaterials: const [],
                  bonusPoints: 0,
                  onNavigate: _focusSelectedLocation,
                  onViewDetails: () => _showLocationDetails(_selectedLocation!),
                ),
              ),
            const Positioned(left: 12, bottom: 6, child: _DemoMapLabel()),
          ],
        );
      },
    );
  }

  Widget _buildLocationMarker(_MapLocation location) {
    final selected = location == _selectedLocation;
    return Semantics(
      button: true,
      selected: selected,
      label: '${location.name}, demo location',
      child: GestureDetector(
        onTap: () => setState(() => _selectedLocation = location),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: selected ? MapColors.primaryGreen.withAlpha(35) : null,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: MapColors.primaryGreen, width: 2)
                : null,
          ),
          child: MapMarkerWidget(type: location.type, label: location.label),
        ),
      ),
    );
  }

  Widget _buildExampleUserMarker() {
    return Semantics(
      button: true,
      label: 'Example location, demo marker only',
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedLocation = null);
          _showMessage(
            'This is an illustrative marker, not your GPS location.',
          );
        },
        child: const MapMarkerWidget(
          type: MarkerType.userLocation,
          label: 'Example location',
        ),
      ),
    );
  }

  Widget _emptySearchResult() {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      color: MapColors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.search_off, color: MapColors.grayText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No demo points match this search or filter.',
                style: MapTextStyles.searchHint.copyWith(
                  color: MapColors.darkText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Column(
      children: [
        _controlButton(
          icon: Icons.directions,
          bgColor: MapColors.brightGreen,
          iconColor: MapColors.white,
          size: 36,
          tooltip: 'Focus selected demo point',
          onTap: _focusSelectedLocation,
        ),
        const SizedBox(height: 10),
        _controlButton(
          icon: Icons.my_location_rounded,
          iconColor: MapColors.primaryGreen,
          size: 38,
          tooltip: 'Reset map view',
          onTap: _resetMapView,
        ),
        const SizedBox(height: 10),
        _controlButton(
          icon: Icons.add,
          size: 34,
          tooltip: 'Zoom in',
          onTap: () => _zoomMap(1.25),
        ),
        const SizedBox(height: 8),
        _controlButton(
          icon: Icons.remove,
          size: 34,
          tooltip: 'Zoom out',
          onTap: () => _zoomMap(0.8),
        ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color bgColor = MapColors.white,
    Color iconColor = MapColors.darkText,
    double size = 36,
  }) {
    return Material(
      color: bgColor,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: iconColor, size: size * 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildSpotsBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MapColors.lightGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MapColors.primaryGreen.withAlpha(60)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: MapTextStyles.spotsBadge.copyWith(fontSize: 16),
          ),
          const Text('SPOTS', style: MapTextStyles.spotsBadge),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: MapColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_outlined, 'Home', index: 0),
              _navItem(Icons.map_outlined, 'Map', index: 1, selected: true),
              _scanButton(),
              _navItem(Icons.card_giftcard_outlined, 'Rewards', index: 2),
              _navItem(Icons.person_outline_rounded, 'Profile', index: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label, {
    required int index,
    bool selected = false,
  }) {
    return InkWell(
      onTap: () => selectAppTab(context, index),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? MapColors.primaryGreen : MapColors.grayText,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: MapTextStyles.navLabel.copyWith(
                color: selected ? MapColors.primaryGreen : MapColors.grayText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scanButton() {
    return Transform.translate(
      offset: const Offset(0, -14),
      child: Material(
        color: MapColors.primaryGreen,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => openAppScanner(context),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: MapColors.white,
                  size: 24,
                ),
                Text(
                  'Scan',
                  style: MapTextStyles.navLabel.copyWith(
                    color: MapColors.white,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _outlinedCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    double size = 40,
    double iconSize = 20,
  }) {
    return Material(
      color: MapColors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: MapColors.darkText, size: iconSize),
          ),
        ),
      ),
    );
  }

  void _selectFirstVisibleLocation() {
    final visible = _visibleLocations;
    if (_selectedLocation != null && visible.contains(_selectedLocation)) {
      return;
    }
    _selectedLocation = visible.isEmpty ? null : visible.first;
  }

  void _zoomMap(double factor) {
    final current = _transformationController.value;
    final currentScale = current.getMaxScaleOnAxis();
    final nextScale = (currentScale * factor).clamp(0.7, 4.0);
    final ratio = nextScale / currentScale;
    final center = Offset(_mapSize.width / 2, _mapSize.height / 2);
    final tx = current.entry(0, 3);
    final ty = current.entry(1, 3);
    _transformationController.value = Matrix4.identity()
      ..setEntry(0, 0, nextScale)
      ..setEntry(1, 1, nextScale)
      ..setEntry(0, 3, center.dx - (center.dx - tx) * ratio)
      ..setEntry(1, 3, center.dy - (center.dy - ty) * ratio);
  }

  void _resetMapView() {
    _transformationController.value = Matrix4.identity();
  }

  void _focusSelectedLocation() {
    final location = _selectedLocation;
    if (location == null) {
      _showMessage('Select a demo point first.');
      return;
    }
    final scale = 1.6;
    final x = _mapSize.width * location.x;
    final y = _mapSize.height * location.y;
    _transformationController.value = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, _mapSize.width / 2 - x * scale)
      ..setEntry(1, 3, _mapSize.height / 2 - y * scale);
  }

  void _showFilters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Filter demo points'),
              subtitle: Text('Choose a material category'),
            ),
            ListTile(
              leading: const Icon(Icons.public),
              title: const Text('All categories'),
              trailing: _selectedCategoryIndex == null
                  ? const Icon(Icons.check, color: MapColors.primaryGreen)
                  : null,
              onTap: () {
                setState(() {
                  _selectedCategoryIndex = null;
                  _selectFirstVisibleLocation();
                });
                Navigator.pop(context);
              },
            ),
            for (var index = 0; index < _categories.length; index++)
              ListTile(
                leading: const Icon(Icons.recycling),
                title: Text(_categories[index]),
                trailing: _selectedCategoryIndex == index
                    ? const Icon(Icons.check, color: MapColors.primaryGreen)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedCategoryIndex = index;
                    _selectFirstVisibleLocation();
                  });
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showMapOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const ListTile(title: Text('Map options')),
            ListTile(
              leading: const Icon(Icons.eco_outlined),
              title: const Text('Environmental Impact'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(this.context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EnvironmentalImpactScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: const Text('Drop-off points'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(this.context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DropOffPointsScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.my_location_rounded),
              title: const Text('Reset map view'),
              onTap: () {
                Navigator.pop(context);
                _resetMapView();
              },
            ),
            ListTile(
              leading: const Icon(Icons.filter_list),
              title: const Text('Filter demo points'),
              onTap: () {
                Navigator.pop(context);
                _showFilters();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationDetails(_MapLocation location) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location.name),
        content: const Text(
          'Illustrative demo point. Verified address, materials, hours, and '
          'coordinates have not been added.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MapLocation {
  const _MapLocation({
    required this.name,
    required this.type,
    required this.category,
    required this.x,
    required this.y,
    this.label,
  });

  final String name;
  final String? label;
  final MarkerType type;
  final String category;
  final double x;
  final double y;
}

class _DemoMapLabel extends StatelessWidget {
  const _DemoMapLabel();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MapColors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          'Illustrative demo map',
          style: MapTextStyles.navLabel.copyWith(color: MapColors.grayText),
        ),
      ),
    );
  }
}

class _MockMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawStreets(canvas, size);
    _drawParks(canvas, size);
    _drawRoute(canvas, size);
  }

  void _drawBackground(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = MapColors.mapBackground,
    );
  }

  void _drawStreets(Canvas canvas, Size size) {
    final streetPaint = Paint()
      ..color = MapColors.white90
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    final vSpacing = size.width / 4;
    for (var i = 1; i < 4; i++) {
      final x = vSpacing * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), streetPaint);
    }

    final hSpacing = size.height / 5;
    for (var i = 1; i < 5; i++) {
      final y = hSpacing * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), streetPaint);
    }

    final centerLine = Paint()
      ..color = MapColors.white
      ..strokeWidth = 2;
    for (var i = 1; i < 4; i++) {
      final x = vSpacing * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), centerLine);
    }
    for (var i = 1; i < 5; i++) {
      final y = hSpacing * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), centerLine);
    }
  }

  void _drawParks(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = MapColors.mutedGreen.withAlpha(45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.05, size.height * 0.25, 55, 45),
        const Radius.circular(6),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.55, size.height * 0.5, 65, 35),
        const Radius.circular(6),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.3, size.height * 0.7, 50, 40),
        const Radius.circular(6),
      ),
      parkPaint,
    );
  }

  void _drawRoute(Canvas canvas, Size size) {
    final routePaint = Paint()
      ..color = MapColors.softGreen
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.38, size.height * 0.52)
      ..lineTo(size.width * 0.48, size.height * 0.40)
      ..lineTo(size.width * 0.55, size.height * 0.28)
      ..lineTo(size.width * 0.62, size.height * 0.14);
    const dash = 8.0;
    const gap = 6.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), routePaint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
