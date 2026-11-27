import 'package:flutter/material.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../constants/map_colors.dart';
import 'green_hub_details_screen.dart';
import '../widgets/map_marker.dart';

enum _LocationFilter {
  all,
  nearest,
  favorites,
  openAllDay
}

enum _ScreenMode { map, list }

class DropOffPointsScreen
    extends StatefulWidget {
  const DropOffPointsScreen(
      {super.key});

  @override
  State<DropOffPointsScreen>
      createState() =>
          _DropOffPointsScreenState();
}

class _DropOffPointsScreenState
    extends State<DropOffPointsScreen> {
  static const _locations =
      <_DemoLocation>[
    _DemoLocation(
      id: 'green-hub-central',
      name: 'Green Hub Central',
      address:
          '14 Oak St · Demo district',
      distanceKm: 2.5,
      rating: 4.9,
      reviewCount: 128,
      hours: 'Open until 7:00 PM',
      isOpenAllDay: false,
      materials: [
        'Plastic',
        'Glass',
        'Paper',
        'Electronics'
      ],
      markerType: MarkerType.greenHub,
      x: 0.5,
      y: 0.64,
      points: 20,
      label: 'Central Hub',
    ),
    _DemoLocation(
      id: 'east-river-eco-point',
      name: 'East River Eco-Point',
      address:
          '88 Waterway Blvd · Demo district',
      distanceKm: 3.8,
      rating: 4.7,
      reviewCount: 84,
      hours: 'Open 24/7',
      isOpenAllDay: true,
      materials: [
        'Plastic',
        'Glass',
        'Paper'
      ],
      markerType: MarkerType.ecoCollect,
      x: 0.19,
      y: 0.37,
      points: 15,
      label: 'Eco-Point',
    ),
    _DemoLocation(
      id: 'oak-street-bin',
      name: 'Oak Street Smart Bin',
      address:
          '6 Oak St · Demo district',
      distanceKm: 1.2,
      rating: 4.6,
      reviewCount: 42,
      hours: 'Open 24/7',
      isOpenAllDay: true,
      materials: ['Plastic', 'Glass'],
      markerType: MarkerType.smartBin,
      x: 0.77,
      y: 0.28,
      points: 10,
      label: 'Smart Bin',
    ),
    _DemoLocation(
      id: 'community-bio-point',
      name: 'Community BioPoint',
      address:
          '21 Garden Ave · Demo district',
      distanceKm: 5.1,
      rating: 4.8,
      reviewCount: 63,
      hours: 'Open until 6:00 PM',
      isOpenAllDay: false,
      materials: [
        'Paper',
        'Electronics'
      ],
      markerType: MarkerType.bioPoint,
      x: 0.83,
      y: 0.67,
      points: 12,
      label: 'BioPoint',
    ),
  ];

  final _searchController =
      TextEditingController();
  final _mapTransform =
      TransformationController();
  final _favorites = <String>{
    'east-river-eco-point'
  };

  _LocationFilter _filter =
      _LocationFilter.all;
  _ScreenMode _mode = _ScreenMode.map;
  String _query = '';
  String _selectedId =
      'green-hub-central';
  Size _mapSize = Size.zero;

  List<_DemoLocation>
      get _visibleLocations {
    final query =
        _query.trim().toLowerCase();
    final locations =
        _locations.where((location) {
      final matchesText =
          query.isEmpty ||
              location.name
                  .toLowerCase()
                  .contains(query) ||
              location.address
                  .toLowerCase()
                  .contains(query);
      final matchesFilter =
          switch (_filter) {
        _LocationFilter.all ||
        _LocationFilter.nearest =>
          true,
        _LocationFilter.favorites =>
          _favorites
              .contains(location.id),
        _LocationFilter.openAllDay =>
          location.isOpenAllDay,
      };
      return matchesText &&
          matchesFilter;
    }).toList();

    if (_filter ==
        _LocationFilter.nearest) {
      locations.sort((a, b) => a
          .distanceKm
          .compareTo(b.distanceKm));
    }
    return locations;
  }

  _DemoLocation? get _selectedLocation {
    for (final location
        in _visibleLocations) {
      if (location.id == _selectedId)
        return location;
    }
    return null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapTransform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locations = _visibleLocations;
    final selected = _selectedLocation;

    return Scaffold(
      backgroundColor:
          _ScreenColors.mint,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets
                        .only(
                        bottom: 12),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .stretch,
                  children: [
                    _buildBrandHeader(),
                    _buildTitleRow(),
                    _buildSearchRow(),
                    _buildFilters(),
                    const SizedBox(
                        height: 10),
                    if (_mode ==
                        _ScreenMode.map)
                      _buildMap(
                          locations)
                    else
                      _buildList(
                          locations),
                    if (selected !=
                        null) ...[
                      const SizedBox(
                          height: 10),
                      _buildSelectedCard(
                          selected),
                      const SizedBox(
                          height: 12),
                      _buildNearbySection(
                          locations,
                          selected),
                    ] else
                      _buildEmptyState(),
                  ],
                ),
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
              18, 8, 14, 2),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            padding:
                const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(
                      8),
            ),
            child: Image.asset(
              'assets/Regain Eco Renewal Logo.png',
              fit: BoxFit.contain,
              semanticLabel:
                  'ReGain logo',
            ),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              Text(
                'ReGain',
                style: TextStyle(
                  color: _ScreenColors
                      .green,
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w700,
                  height: 1,
                ),
              ),
              Text(
                'Map',
                style: TextStyle(
                    color: _ScreenColors
                        .textSoft,
                    fontSize: 9),
              ),
            ],
          ),
          const Spacer(),
          _headerButton(
            icon: Icons
                .notifications_none_rounded,
            label: 'Notifications',
            onTap: () => _showMessage(
                'No new notifications.'),
          ),
          _headerButton(
            icon: Icons
                .account_circle_outlined,
            label: 'Profile',
            onTap: () => selectAppTab(
                context, 3),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return IconButton(
      visualDensity:
          VisualDensity.compact,
      tooltip: label,
      onPressed: onTap,
      icon: Icon(icon,
          size: 20,
          color: _ScreenColors.text),
    );
  }

  Widget _buildTitleRow() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
              12, 4, 16, 8),
      child: Row(
        children: [
          _roundButton(
            icon: Icons
                .arrow_back_rounded,
            label: 'Back',
            onTap: () =>
                Navigator.of(context)
                    .maybePop(),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Drop-off Points',
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    _ScreenColors.text,
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
          _modeToggle(
              _ScreenMode.map,
              Icons.map_outlined,
              'Map'),
          _modeToggle(
              _ScreenMode.list,
              Icons.view_list_rounded,
              'List'),
        ],
      ),
    );
  }

  Widget _modeToggle(_ScreenMode mode,
      IconData icon, String label) {
    final selected = _mode == mode;
    return InkWell(
      onTap: () =>
          setState(() => _mode = mode),
      borderRadius:
          BorderRadius.circular(15),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white
              : Colors.transparent,
          borderRadius:
              BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 13,
              color: selected
                  ? _ScreenColors.green
                  : _ScreenColors
                      .textSoft,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? _ScreenColors
                        .green
                    : _ScreenColors
                        .textSoft,
                fontSize: 10,
                fontWeight: selected
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchRow() {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 38,
              padding: const EdgeInsets
                  .symmetric(
                  horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius
                        .circular(22),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons
                        .search_rounded,
                    color: _ScreenColors
                        .textSoft,
                    size: 18,
                  ),
                  const SizedBox(
                      width: 6),
                  Expanded(
                    child: TextField(
                      controller:
                          _searchController,
                      onChanged:
                          (value) =>
                              setState(
                                  () {
                        _query = value;
                        _selectAvailableLocation();
                      }),
                      style:
                          const TextStyle(
                        color:
                            _ScreenColors
                                .text,
                        fontSize: 11,
                      ),
                      decoration:
                          const InputDecoration(
                        hintText:
                            'Search city, street or bin...',
                        hintStyle:
                            TextStyle(
                          color: _ScreenColors
                              .textSoft,
                          fontSize: 10,
                        ),
                        border:
                            InputBorder
                                .none,
                        isCollapsed:
                            true,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController
                            .clear();
                        setState(() {
                          _query = '';
                          _selectAvailableLocation();
                        });
                      },
                      child: const Icon(
                        Icons
                            .close_rounded,
                        size: 16,
                        color:
                            _ScreenColors
                                .textSoft,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _roundButton(
            icon: Icons.tune_rounded,
            label: 'Filters',
            onTap: _showFilterOptions,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    const filters = [
      (
        filter: _LocationFilter.all,
        label: 'All',
        icon: Icons.public
      ),
      (
        filter: _LocationFilter.nearest,
        label: 'Nearest',
        icon: Icons.near_me_outlined,
      ),
      (
        filter:
            _LocationFilter.favorites,
        label: 'Favorites',
        icon:
            Icons.star_outline_rounded,
      ),
      (
        filter:
            _LocationFilter.openAllDay,
        label: '24/7',
        icon: Icons.access_time_rounded,
      ),
    ];

    return SizedBox(
      height: 32,
      child: ListView.separated(
        padding:
            const EdgeInsets.symmetric(
                horizontal: 12),
        scrollDirection:
            Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context,
                index) =>
            const SizedBox(width: 5),
        itemBuilder: (context, index) {
          final item = filters[index];
          final active =
              _filter == item.filter;
          return InkWell(
            onTap: () => setState(() {
              _filter = item.filter;
              _selectAvailableLocation();
            }),
            borderRadius:
                BorderRadius.circular(
                    16),
            child: Container(
              padding: const EdgeInsets
                  .symmetric(
                  horizontal: 9,
                  vertical: 5),
              decoration: BoxDecoration(
                color: active
                    ? _ScreenColors
                        .green
                    : Colors.white,
                borderRadius:
                    BorderRadius
                        .circular(16),
                border: Border.all(
                  color: active
                      ? _ScreenColors
                          .green
                      : _ScreenColors
                          .border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: 12,
                    color: active
                        ? Colors.white
                        : _ScreenColors
                            .text,
                  ),
                  const SizedBox(
                      width: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: active
                          ? Colors.white
                          : _ScreenColors
                              .text,
                      fontSize: 9,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
                  ),
                  if (item.filter ==
                      _LocationFilter
                          .all) ...[
                    const SizedBox(
                        width: 3),
                    Text(
                      '(${_visibleLocations.length})',
                      style: TextStyle(
                        color: active
                            ? Colors
                                .white
                            : _ScreenColors
                                .textSoft,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMap(
      List<_DemoLocation> locations) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mapHeight =
            (MediaQuery.sizeOf(context)
                        .height *
                    0.17)
                .clamp(
          112.0,
          170.0,
        );
        _mapSize = Size(
            constraints.maxWidth,
            mapHeight);
        return Padding(
          padding: const EdgeInsets
              .symmetric(
              horizontal: 12),
          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(
                    14),
            child: SizedBox(
              height: mapHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  InteractiveViewer(
                    transformationController:
                        _mapTransform,
                    minScale: 1,
                    maxScale: 4,
                    boundaryMargin:
                        const EdgeInsets
                            .all(180),
                    child: SizedBox(
                      width: constraints
                          .maxWidth,
                      height: mapHeight,
                      child: Stack(
                        children: [
                          const Positioned
                              .fill(
                            child: CustomPaint(
                                painter:
                                    _StreetMapPainter()),
                          ),
                          for (final location
                              in locations)
                            Positioned(
                              left: _mapSize
                                      .width *
                                  location
                                      .x,
                              top: _mapSize
                                      .height *
                                  location
                                      .y,
                              child: _mapMarker(
                                  location),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: _nearbyBadge(
                        locations
                            .length),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: _roundButton(
                      icon: Icons
                          .my_location_rounded,
                      label:
                          'Reset map view',
                      onTap: _resetMap,
                    ),
                  ),
                  const Positioned(
                      left: 7,
                      bottom: 4,
                      child:
                          _MapDemoNotice()),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mapMarker(
      _DemoLocation location) {
    final isSelected =
        location.id == _selectedId;
    return GestureDetector(
      onTap: () => setState(() =>
          _selectedId = location.id),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(
                milliseconds: 150),
            padding:
                const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isSelected
                  ? _ScreenColors.green
                      .withAlpha(45)
                  : null,
              border: isSelected
                  ? Border.all(
                      color:
                          _ScreenColors
                              .green,
                      width: 1.5)
                  : null,
              shape: BoxShape.circle,
            ),
            child: MapMarkerWidget(
                type: location
                    .markerType),
          ),
          if (isSelected)
            Container(
              margin:
                  const EdgeInsets.only(
                      top: 2),
              padding: const EdgeInsets
                  .symmetric(
                  horizontal: 5,
                  vertical: 2),
              decoration: BoxDecoration(
                color:
                    _ScreenColors.green,
                borderRadius:
                    BorderRadius
                        .circular(8),
              ),
              child: Text(
                location.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _nearbyBadge(int count) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 4),
      decoration: BoxDecoration(
        color:
            Colors.white.withAlpha(240),
        borderRadius:
            BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle,
              size: 6,
              color:
                  _ScreenColors.green),
          const SizedBox(width: 4),
          Text(
            '$count hubs near you · demo',
            style: const TextStyle(
              color: _ScreenColors.text,
              fontSize: 8,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
      List<_DemoLocation> locations) {
    if (locations.isEmpty)
      return const SizedBox(
          height: 112);
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 12),
      child: Material(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints:
              const BoxConstraints(
                  maxHeight: 170),
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets
                .symmetric(vertical: 4),
            itemCount: locations.length,
            separatorBuilder:
                (context, index) =>
                    const Divider(
              height: 1,
              indent: 50,
              color:
                  _ScreenColors.border,
            ),
            itemBuilder:
                (context, index) {
              final location =
                  locations[index];
              return ListTile(
                dense: false,
                leading: MapMarkerWidget(
                    type: location
                        .markerType),
                title: Text(
                  location.name,
                  style:
                      const TextStyle(
                    color: _ScreenColors
                        .text,
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${location.distanceKm.toStringAsFixed(1)} km · ${location.address}',
                  maxLines: 1,
                  overflow: TextOverflow
                      .ellipsis,
                  style:
                      const TextStyle(
                    color: _ScreenColors
                        .textSoft,
                    fontSize: 9,
                  ),
                ),
                trailing: IconButton(
                  tooltip: _favorites
                          .contains(
                              location
                                  .id)
                      ? 'Remove favorite'
                      : 'Add favorite',
                  onPressed: () =>
                      _toggleFavorite(
                          location),
                  icon: Icon(
                    _favorites.contains(
                            location.id)
                        ? Icons
                            .bookmark_rounded
                        : Icons
                            .bookmark_border_rounded,
                    size: 18,
                    color: _ScreenColors
                        .green,
                  ),
                ),
                onTap: () => setState(
                    () => _selectedId =
                        location.id),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedCard(
      _DemoLocation location) {
    final isFavorite = _favorites
        .contains(location.id);
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 12),
      child: Container(
        padding:
            const EdgeInsets.fromLTRB(
                11, 9, 11, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(
              color:
                  MapColors.darkShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        _openLocationDetails(
                            location),
                    child: Padding(
                      padding:
                          const EdgeInsets
                              .symmetric(
                              vertical:
                                  6),
                      child: Text(
                        location.name,
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          color:
                              _ScreenColors
                                  .text,
                          fontSize: 12,
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity:
                      VisualDensity
                          .compact,
                  constraints:
                      const BoxConstraints
                          .tightFor(
                    width: 30,
                    height: 30,
                  ),
                  tooltip: isFavorite
                      ? 'Remove favorite'
                      : 'Add favorite',
                  onPressed: () =>
                      _toggleFavorite(
                          location),
                  icon: Icon(
                    isFavorite
                        ? Icons
                            .bookmark_rounded
                        : Icons
                            .bookmark_border_rounded,
                    color: _ScreenColors
                        .green,
                    size: 17,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: MapColors
                      .mutedGreen,
                  size: 12,
                ),
                const SizedBox(
                    width: 2),
                Text(
                  location.rating
                      .toStringAsFixed(
                          1),
                  style:
                      const TextStyle(
                    color: _ScreenColors
                        .text,
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
                Text(
                  ' (${location.reviewCount} demo reviews) · ',
                  style:
                      const TextStyle(
                    color: _ScreenColors
                        .textSoft,
                    fontSize: 8,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration:
                      BoxDecoration(
                    color: MapColors
                        .lightGreen,
                    borderRadius:
                        BorderRadius
                            .circular(
                                6),
                  ),
                  child: const Text(
                    'Demo verified',
                    style: TextStyle(
                      color:
                          _ScreenColors
                              .green,
                      fontSize: 8,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets
                  .symmetric(
                  horizontal: 8,
                  vertical: 7),
              decoration: BoxDecoration(
                color: _ScreenColors
                    .paleMint,
                borderRadius:
                    BorderRadius
                        .circular(9),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons
                        .place_outlined,
                    color: _ScreenColors
                        .green,
                    size: 13,
                  ),
                  const SizedBox(
                      width: 4),
                  Text(
                    '${location.distanceKm.toStringAsFixed(1)} km away',
                    style:
                        const TextStyle(
                      color:
                          _ScreenColors
                              .text,
                      fontSize: 8,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
                  ),
                  const SizedBox(
                      width: 7),
                  const Text(
                    '•',
                    style: TextStyle(
                      color:
                          _ScreenColors
                              .textSoft,
                      fontSize: 8,
                    ),
                  ),
                  const SizedBox(
                      width: 5),
                  Expanded(
                    child: Text(
                      location.address,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        color:
                            _ScreenColors
                                .textSoft,
                        fontSize: 8,
                      ),
                    ),
                  ),
                  Text(
                    location.hours,
                    style:
                        const TextStyle(
                      color:
                          _ScreenColors
                              .green,
                      fontSize: 8,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'ACCEPTED MATERIALS · DEMO',
              style: TextStyle(
                color: _ScreenColors
                    .textSoft,
                fontSize: 7,
                fontWeight:
                    FontWeight.w600,
                letterSpacing: 0.35,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                for (final material
                    in location
                        .materials)
                  _materialChip(
                      material),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    icon: Icons
                        .directions_rounded,
                    label: 'Directions',
                    primary: true,
                    onTap: () =>
                        _showMessage(
                      'Directions are unavailable for demo locations.',
                    ),
                  ),
                ),
                const SizedBox(
                    width: 6),
                Expanded(
                  child: _actionButton(
                    icon: Icons
                        .call_rounded,
                    label: 'Call Hub',
                    onTap: () =>
                        _showMessage(
                      'Calling is unavailable: this demo location has no phone number.',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _materialChip(
      String material) {
    final (icon, tint) =
        switch (material) {
      'Plastic' => (
          Icons.recycling_rounded,
          MapColors.primaryGreen
        ),
      'Glass' => (
          Icons.wine_bar_outlined,
          MapColors.softGreen
        ),
      'Paper' => (
          Icons.description_outlined,
          MapColors.mutedGreen
        ),
      _ => (
          Icons.devices_outlined,
          MapColors.darkGreen
        ),
    };
    return Container(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 3),
      decoration: BoxDecoration(
        color: _ScreenColors.paleMint,
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 9, color: tint),
          const SizedBox(width: 3),
          Text(
            material,
            style: const TextStyle(
              color: _ScreenColors.text,
              fontSize: 8,
              fontWeight:
                  FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool primary = false,
  }) {
    return Material(
      color: primary
          ? _ScreenColors.green
          : _ScreenColors.paleMint,
      borderRadius:
          BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(19),
        child: SizedBox(
          height: 34,
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .center,
            children: [
              Icon(
                icon,
                size: 12,
                color: primary
                    ? Colors.white
                    : _ScreenColors
                        .green,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: primary
                      ? Colors.white
                      : _ScreenColors
                          .green,
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNearbySection(
    List<_DemoLocation> locations,
    _DemoLocation selected,
  ) {
    final nearby = locations.where(
        (location) =>
            location.id != selected.id);
    final next = nearby.isEmpty
        ? null
        : nearby.first;
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Other Locations Nearby',
                  style: TextStyle(
                    color: _ScreenColors
                        .text,
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                style: TextButton
                    .styleFrom(
                  minimumSize:
                      Size.zero,
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                  tapTargetSize:
                      MaterialTapTargetSize
                          .shrinkWrap,
                ),
                onPressed: () =>
                    setState(() {
                  _filter =
                      _LocationFilter
                          .all;
                  _mode =
                      _ScreenMode.list;
                  _selectAvailableLocation();
                }),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: _ScreenColors
                        .green,
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (next != null)
            InkWell(
              onTap: () => setState(
                  () => _selectedId =
                      next.id),
              borderRadius:
                  BorderRadius.circular(
                      12),
              child: Container(
                padding:
                    const EdgeInsets
                        .symmetric(
                        horizontal: 8,
                        vertical: 7),
                decoration:
                    BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius
                          .circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 28,
                      width: 28,
                      decoration:
                          BoxDecoration(
                        color:
                            _ScreenColors
                                .paleMint,
                        borderRadius:
                            BorderRadius
                                .circular(
                                    7),
                      ),
                      child: const Icon(
                        Icons
                            .storefront_outlined,
                        color:
                            _ScreenColors
                                .green,
                        size: 16,
                      ),
                    ),
                    const SizedBox(
                        width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            next.name,
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              color: _ScreenColors
                                  .text,
                              fontSize:
                                  9,
                              fontWeight:
                                  FontWeight
                                      .w600,
                            ),
                          ),
                          Text(
                            '${next.distanceKm.toStringAsFixed(1)} km · ${next.address}',
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              color: _ScreenColors
                                  .textSoft,
                              fontSize:
                                  7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      decoration:
                          BoxDecoration(
                        color: MapColors
                            .lightGreen,
                        borderRadius:
                            BorderRadius
                                .circular(
                                    7),
                      ),
                      child: Text(
                        '+${next.points} Pts',
                        style:
                            const TextStyle(
                          color:
                              _ScreenColors
                                  .text,
                          fontSize: 7,
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const Padding(
              padding:
                  EdgeInsets.symmetric(
                      vertical: 8),
              child: Text(
                'No other demo locations match this filter.',
                style: TextStyle(
                    color: _ScreenColors
                        .textSoft,
                    fontSize: 9),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
              Icons.search_off_rounded,
              color: _ScreenColors
                  .textSoft),
          const SizedBox(height: 6),
          const Text(
            'No demo locations match your search or filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _ScreenColors
                    .textSoft,
                fontSize: 11),
          ),
          TextButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _query = '';
                _filter =
                    _LocationFilter.all;
                _selectAvailableLocation();
              });
            },
            child: const Text(
                'Clear search and filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: MapColors.lightGreen,
        border: Border(
            top: BorderSide(
                color: MapColors
                    .borderGray)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceAround,
            children: [
              _navItem(
                  Icons.home_outlined,
                  'Home',
                  index: 0),
              _navItem(
                  Icons
                      .explore_outlined,
                  'Map',
                  index: 1,
                  selected: true),
              _scanNavItem(),
              _navItem(
                  Icons
                      .card_giftcard_outlined,
                  'Rewards',
                  index: 2),
              _navItem(
                  Icons
                      .person_outline_rounded,
                  'Profile',
                  index: 3),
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
      onTap: () =>
          selectAppTab(context, index),
      child: SizedBox(
        width: 44,
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? _ScreenColors.green
                  : _ScreenColors
                      .textSoft,
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? _ScreenColors
                        .green
                    : _ScreenColors
                        .textSoft,
                fontSize: 7,
                fontWeight: selected
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scanNavItem() {
    return Transform.translate(
      offset: const Offset(0, -8),
      child: Material(
        color: _ScreenColors.green,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder:
              const CircleBorder(),
          onTap: () =>
              openAppScanner(context),
          child: const SizedBox(
            height: 38,
            width: 38,
            child: Icon(
              Icons
                  .qr_code_scanner_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder:
            const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 30,
          width: 30,
          child: Tooltip(
            message: label,
            child: Icon(icon,
                size: 15,
                color: _ScreenColors
                    .green),
          ),
        ),
      ),
    );
  }

  void _toggleFavorite(
      _DemoLocation location) {
    setState(() {
      if (!_favorites.add(location.id))
        _favorites.remove(location.id);
      _selectAvailableLocation();
    });
  }

  void _selectAvailableLocation() {
    final locations = _visibleLocations;
    if (locations.any((location) =>
        location.id == _selectedId))
      return;
    if (locations.isNotEmpty) {
      _selectedId = locations.first.id;
    }
  }

  void _resetMap() {
    _mapTransform.value =
        Matrix4.identity();
  }

  void _showFilterOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                  'Filter demo locations'),
              subtitle: Text(
                  'Filters also apply to your search.'),
            ),
            for (final item
                in _LocationFilter
                    .values)
              ListTile(
                title: Text(
                    _filterLabel(item)),
                trailing: _filter ==
                        item
                    ? const Icon(
                        Icons.check,
                        color:
                            _ScreenColors
                                .green)
                    : null,
                onTap: () {
                  setState(() {
                    _filter = item;
                    _selectAvailableLocation();
                  });
                  Navigator.pop(
                      context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showLocationDetails(
      _DemoLocation location) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location.name),
        content: Text(
          '${location.address}\n\n'
          '${location.distanceKm.toStringAsFixed(1)} km away · ${location.hours}\n\n'
          'Accepted materials: ${location.materials.join(', ')}.\n\n'
          'This is local demo information. No verified address, contact '
          'number, or navigation coordinates are available.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openLocationDetails(
      _DemoLocation location) {
    if (location.id ==
        'green-hub-central') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
            builder: (_) =>
                const GreenHubDetailsScreen()),
      );
      return;
    }
    _showLocationDetails(location);
  }

  String _filterLabel(
          _LocationFilter filter) =>
      switch (filter) {
        _LocationFilter.all => 'All',
        _LocationFilter.nearest =>
          'Nearest',
        _LocationFilter.favorites =>
          'Favorites',
        _LocationFilter.openAllDay =>
          'Open 24/7',
      };

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(message)));
  }
}

class _DemoLocation {
  const _DemoLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.hours,
    required this.isOpenAllDay,
    required this.materials,
    required this.markerType,
    required this.x,
    required this.y,
    required this.points,
    required this.label,
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String hours;
  final bool isOpenAllDay;
  final List<String> materials;
  final MarkerType markerType;
  final double x;
  final double y;
  final int points;
  final String label;
}

class _ScreenColors {
  static const mint =
      MapColors.lightGreen;
  static const paleMint =
      MapColors.lightGreen;
  static const green =
      MapColors.primaryGreen;
  static const text =
      MapColors.darkText;
  static const textSoft =
      MapColors.grayText;
  static const border =
      MapColors.borderGray;
}

class _MapDemoNotice
    extends StatelessWidget {
  const _MapDemoNotice();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color:
            Colors.white.withAlpha(225),
        borderRadius:
            BorderRadius.circular(5),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(
            horizontal: 4, vertical: 2),
        child: Text(
          'Illustrative demo map · not to scale',
          style: TextStyle(
              color: _ScreenColors
                  .textSoft,
              fontSize: 6),
        ),
      ),
    );
  }
}

class _StreetMapPainter
    extends CustomPainter {
  const _StreetMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color =
            MapColors.mapBackground,
    );

    final blockPaint = Paint()
      ..color = MapColors.lightGreen;
    for (var row = 0; row < 3; row++) {
      for (var column = 0;
          column < 6;
          column++) {
        if ((row + column) % 4 == 0)
          continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              column * size.width / 6 +
                  4,
              row * size.height / 3 + 4,
              size.width / 6 - 8,
              size.height / 3 - 8,
            ),
            const Radius.circular(4),
          ),
          blockPaint,
        );
      }
    }

    final roadPaint = Paint()
      ..color = MapColors.white
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var column = 1;
        column < 6;
        column++) {
      final x = size.width * column / 6;
      canvas.drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          roadPaint);
    }
    for (var row = 1; row < 3; row++) {
      final y = size.height * row / 3;
      canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          roadPaint);
    }

    final parkPaint = Paint()
      ..color = MapColors.softGreen;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.7,
            size.height * 0.38, 32, 18),
        const Radius.circular(4),
      ),
      parkPaint,
    );
    _drawLabel(
        canvas,
        'Oak St',
        Offset(size.width * 0.27,
            size.height * 0.2));
    _drawLabel(
      canvas,
      'River Walk',
      Offset(size.width * 0.68,
          size.height * 0.8),
    );
    _drawLabel(
      canvas,
      'Garden Ave',
      Offset(size.width * 0.42,
          size.height * 0.8),
    );
  }

  void _drawLabel(Canvas canvas,
      String label, Offset position) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
            color: MapColors.grayText,
            fontSize: 7),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(
          covariant _StreetMapPainter
              oldDelegate) =>
      false;
}
