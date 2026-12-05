import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../data/google_maps_ready.dart';

enum _TravelMode { driving, walking }

class RecyclingMapScreen extends StatefulWidget {
  const RecyclingMapScreen({super.key, this.destination});

  final RecyclingPoint? destination;

  @override
  State<RecyclingMapScreen> createState() => _RecyclingMapScreenState();
}

class _RecyclingMapScreenState extends State<RecyclingMapScreen> {
  static const _cairo = LatLng(30.036, 31.437);
  static const _routingUrl = String.fromEnvironment(
    'REGAIN_ROUTING_URL',
    defaultValue:
        'https://routing.openstreetmap.de/routed-car/route/v1/driving/',
  );
  static const _walkingRoutingUrl = String.fromEnvironment(
    'REGAIN_WALKING_URL',
    defaultValue:
        'https://routing.openstreetmap.de/routed-foot/route/v1/driving/',
  );
  final _client = http.Client();
  GoogleMapController? _controller;
  late final Future<bool> _mapReady = ensureGoogleMapsReady();
  late RecyclingPoint? _destination = widget.destination;
  LatLng? _origin;
  List<LatLng> _route = const [];
  String? _routeStatus;
  bool _routing = false;
  bool _listMode = false;
  bool _favoritesOnly = false;
  final _favorites = <RecyclingPoint>{};
  Iterable<RecyclingPoint> get _points =>
      _favoritesOnly ? _favorites : cairoRecyclingPoints;
  _TravelMode _mode = _TravelMode.driving;

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Future<void> _startFromLocation() async {
    if (_routing || _destination == null) return;
    setState(() {
      _routing = true;
      _routeStatus = 'Finding your location…';
    });
    try {
      if (!kIsWeb) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          throw StateError('Location permission unavailable');
        }
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 12),
      );
      if (!mounted) return;
      await _findRoute(LatLng(position.latitude, position.longitude));
    } catch (_) {
      if (mounted) {
        setState(() {
          _routeStatus =
              'Location unavailable. Tap the map to choose a starting point.';
          _routing = false;
        });
      }
    }
  }

  Future<void> _findRoute(LatLng origin) async {
    final destination = _destination?.location;
    if (destination == null) return;
    setState(() {
      _origin = origin;
      _route = const [];
      _routeStatus = 'Finding a ${_mode.name} route…';
      _routing = true;
    });
    try {
      String coordinate(LatLng point) =>
          '${point.longitude.toStringAsFixed(5)},${point.latitude.toStringAsFixed(5)}';
      final endpoint =
          _mode == _TravelMode.walking ? _walkingRoutingUrl : _routingUrl;
      final uri = Uri.parse(
        '$endpoint${coordinate(origin)};${coordinate(destination)}',
      ).replace(queryParameters: {
        'overview': 'simplified',
        'geometries': 'geojson',
        'steps': 'false',
      });
      final response = await _client
          .get(
            uri,
            headers: kIsWeb ? null : {'User-Agent': 'ReGain.RecyclingMap'},
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw StateError('Routing unavailable');
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      final routes = body['routes'] as List;
      if (routes.isEmpty) throw StateError('No route');
      final route = routes.first as Map;
      final geometry = route['geometry'] as Map;
      final points = (geometry['coordinates'] as List).map((coordinate) {
        final pair = coordinate as List;
        return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
      }).toList();
      if (points.length < 2) throw StateError('Empty route');
      if (!mounted) return;
      final distance = (route['distance'] as num) / 1000;
      final minutes = ((route['duration'] as num) / 60).ceil();
      setState(() {
        _route = points;
        final mode = _mode == _TravelMode.walking ? 'on foot' : 'by car';
        _routeStatus =
            '${distance.toStringAsFixed(1)} km · about $minutes min $mode';
      });
      await _fitRoute([origin, destination, ...points]);
    } catch (_) {
      if (mounted) {
        setState(() => _routeStatus =
            'Could not find a ${_mode.name} route. Try a different starting point.');
      }
    } finally {
      if (mounted) setState(() => _routing = false);
    }
  }

  Future<void> _openLink(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // The system may have no registered browser.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link.')),
      );
    }
  }

  Future<void> _fitRoute(List<LatLng> points) async {
    final controller = _controller;
    if (controller == null) return;
    var south = points.first.latitude;
    var north = south;
    var west = points.first.longitude;
    var east = west;
    for (final point in points.skip(1)) {
      south = math.min(south, point.latitude);
      north = math.max(north, point.latitude);
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    await controller.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
          southwest: LatLng(south, west), northeast: LatLng(north, east)),
      42,
    ));
  }

  Future<void> _browsePoints() async {
    final point = await showSearch<RecyclingPoint?>(
      context: context,
      delegate: _PointSearch(cairoRecyclingPoints),
    );
    if (mounted && point != null) _showPoint(point);
  }

  void _selectDestination(RecyclingPoint? point) {
    if (_routing) return;
    setState(() {
      _destination = point;
      _origin = null;
      _route = const [];
      _routeStatus = null;
    });
    if (point != null) {
      _controller
          ?.animateCamera(CameraUpdate.newLatLngZoom(point.location, 15));
    }
  }

  void _showPoint(RecyclingPoint point) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (sheet) => Scaffold(
        backgroundColor: const Color(0xFFEAFBF0),
        appBar: AppBar(title: const AppBrand(section: 'Item Details')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.bottomLeft,
                children: [
                  Image.asset('assets/images/hub_front.png',
                      width: double.infinity, height: 225, fit: BoxFit.cover),
                  const Padding(
                      padding: EdgeInsets.all(12),
                      child: Chip(label: Text('Illustrative photo'))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(point.name, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
                child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(point.accessNote))),
            const SizedBox(height: 16),
            const Text('ACCEPTED MATERIALS',
                style: TextStyle(fontWeight: FontWeight.w800)),
            Wrap(spacing: 8, children: [
              for (final material in point.materials)
                Chip(
                    avatar: const Icon(Icons.recycling, size: 18),
                    label: Text(material)),
            ]),
            TextButton(
              onPressed: () => _openLink(point.googleMapsListing),
              child: const Text('View location on Google Maps'),
            ),
            TextButton(
              onPressed: () => _openLink(point.source),
              child: const Text('Recycling source'),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () {
              if (_controller == null) {
                _openLink(point.googleMapsListing);
                return;
              }
              Navigator.pop(sheet);
              setState(() => _listMode = false);
              _selectDestination(point);
            },
            icon: const Icon(Icons.directions_outlined),
            label: const Text('Get Directions'),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFEAFBF0),
        appBar: AppBar(
          title: const AppBrand(section: 'Map'),
          actions: [
            IconButton(
              tooltip: 'Find recycling points',
              onPressed: _routing ? null : _browsePoints,
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        body: FutureBuilder<bool>(
          future: _mapReady,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data != true || _listMode) {
              return _locationsWithoutMap(context);
            }
            return Column(
              children: [
                _mapHeader(),
                Expanded(
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: widget.destination?.location ?? _cairo,
                      zoom: widget.destination == null ? 10.5 : 15,
                    ),
                    onMapCreated: (controller) =>
                        setState(() => _controller = controller),
                    zoomControlsEnabled: true,
                    compassEnabled: true,
                    mapToolbarEnabled: false,
                    myLocationButtonEnabled: false,
                    onTap: (point) {
                      if (_destination != null && !_routing) _findRoute(point);
                    },
                    markers: {
                      for (final point in _points)
                        Marker(
                          markerId: MarkerId(point.name),
                          position: point.location,
                          infoWindow: InfoWindow(title: point.name),
                          onTap: () {
                            if (!_routing) _showPoint(point);
                          },
                        ),
                      if (_origin != null)
                        Marker(
                            markerId: const MarkerId('route-start'),
                            position: _origin!,
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                                BitmapDescriptor.hueAzure)),
                    },
                    polylines: {
                      if (_route.isNotEmpty)
                        Polyline(
                            polylineId: const PolylineId('recycling-route'),
                            points: _route,
                            color: AppColors.primary,
                            width: 6),
                    },
                  ),
                ),
                if (_destination != null)
                  _routePanel(context)
                else
                  ListTile(
                    leading:
                        const Icon(Icons.recycling, color: AppColors.primary),
                    title: Text(
                        '${cairoRecyclingPoints.length} listed recycling locations'),
                    subtitle: const Text(
                        'Select a marker to check materials and directions.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _browsePoints,
                  ),
              ],
            );
          },
        ),
      );

  Widget _locationsWithoutMap(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _mapHeader(),
          if (publicGoogleMapPreview() case final Widget preview) ...[
            Text('Citystars Google Maps preview',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(height: 230, child: preview),
            const SizedBox(height: 8),
          ],
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Google Maps is not connected yet'),
            subtitle: Text(googleMapsConfigured
                ? 'Check the Maps connection and try reopening this screen.'
                : 'The in-app map needs a Google Maps key for this platform.'),
          ),
          if (_points.isEmpty)
            const ListTile(title: Text('No saved locations yet')),
          for (final point in _points) _pointTile(point),
        ],
      );

  Widget _pointTile(RecyclingPoint point) => Card(
        child: ListTile(
          leading: const Icon(Icons.recycling, color: AppColors.primary),
          title: Text(point.name),
          subtitle: Text(point.materials.join(' · ')),
          trailing: IconButton(
            tooltip: _favorites.contains(point)
                ? 'Remove favorite'
                : 'Save location',
            icon: Icon(_favorites.contains(point)
                ? Icons.bookmark
                : Icons.bookmark_outline),
            onPressed: () => setState(() {
              if (!_favorites.remove(point)) _favorites.add(point);
            }),
          ),
          onTap: () => _showPoint(point),
        ),
      );

  Widget _mapHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: Column(
          children: [
            Row(children: [
              const Expanded(
                  child: Text('Drop-off Points',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800))),
              SegmentedButton<bool>(
                selected: {_listMode},
                onSelectionChanged: (value) =>
                    setState(() => _listMode = value.single),
                segments: const [
                  ButtonSegment(value: false, label: Text('Map')),
                  ButtonSegment(value: true, label: Text('List')),
                ],
              ),
            ]),
            TextField(
              readOnly: true,
              onTap: _routing ? null : _browsePoints,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search city, street or bin',
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            Row(children: [
              ChoiceChip(
                  label: const Text('All'),
                  selected: !_favoritesOnly,
                  onSelected: (_) => setState(() => _favoritesOnly = false)),
              const SizedBox(width: 8),
              ChoiceChip(
                  label: const Text('Favorites'),
                  selected: _favoritesOnly,
                  onSelected: (_) => setState(() {
                        _favoritesOnly = true;
                        _listMode = true;
                      })),
            ]),
          ],
        ),
      );

  Widget _routePanel(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_destination!.name,
                style: Theme.of(context).textTheme.titleMedium),
            Text(_routeStatus ?? 'Tap the map to choose a starting point.'),
            const SizedBox(height: 6),
            SegmentedButton<_TravelMode>(
              segments: const [
                ButtonSegment(
                    value: _TravelMode.driving,
                    icon: Icon(Icons.directions_car_outlined),
                    label: Text('Driving')),
                ButtonSegment(
                    value: _TravelMode.walking,
                    icon: Icon(Icons.directions_walk),
                    label: Text('Walking')),
              ],
              selected: {_mode},
              onSelectionChanged: _routing
                  ? null
                  : (selection) {
                      setState(() => _mode = selection.single);
                      final origin = _origin;
                      if (origin != null) _findRoute(origin);
                    },
            ),
            if (_routing) const LinearProgressIndicator(),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _routing ? null : _startFromLocation,
                  icon: const Icon(Icons.my_location),
                  label: const Text('Use my location'),
                ),
                TextButton(
                  onPressed: _routing ? null : () => _selectDestination(null),
                  child: const Text('Clear route'),
                ),
              ],
            ),
          ],
        ),
      );
}

class _PointSearch extends SearchDelegate<RecyclingPoint?> {
  _PointSearch(this.points)
      : super(searchFieldLabel: 'Search places or materials');

  final List<RecyclingPoint> points;

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: 'Clear search',
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final search = query.trim().toLowerCase();
    final matches = points
        .where(
          (point) => '${point.name} ${point.materials.join(' ')}'
              .toLowerCase()
              .contains(search),
        )
        .toList();
    if (matches.isEmpty) {
      return const Center(
          child: Text('No matching recycling points in this area.'));
    }
    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final point = matches[index];
        return ListTile(
          leading: const Icon(Icons.recycling, color: AppColors.primary),
          title: Text(point.name),
          subtitle:
              point.materials.isEmpty ? null : Text(point.materials.join(', ')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => close(context, point),
        );
      },
    );
  }
}

final cairoRecyclingPoints = List<RecyclingPoint>.unmodifiable([
  RecyclingPoint(
    'Dawarha — Citystars, Gate 4',
    const LatLng(30.0729538, 31.3455066),
    const ['plastic bottles', 'cans'],
    Uri.https('www.dawarha.com', '/recyclers'),
    'Pin shows the mall. Check Dawarha for live machine status.',
  ),
  RecyclingPoint(
    'Dawarha — Carrefour Maadi City Centre',
    const LatLng(29.9826, 31.3162),
    const ['plastic bottles', 'cans'],
    Uri.https('www.dawarha.com', '/recyclers'),
    'Pin shows the mall. Check Dawarha for live machine status.',
  ),
  RecyclingPoint(
    'AUC — New Cairo campus recycling stations',
    const LatLng(30.0192, 31.50365),
    const ['plastics', 'cans'],
    Uri.https('www.aucegypt.edu', '/sustainability/resources-management'),
    'Pin shows the campus. Check campus access and ask for the nearest recycling station.',
  ),
  RecyclingPoint(
    'Government District — New Administrative Capital',
    const LatLng(30.00794, 31.74481),
    const ['plastic bottles', 'metal beverage containers'],
    Uri.https('www.eeaa.gov.eg', '/News/23986/Details'),
    'Pin shows the district, near the monorail. The announced machine is in the restaurant area.',
  ),
]);

class RecyclingPoint {
  const RecyclingPoint(
      this.name, this.location, this.materials, this.source, this.accessNote);

  final String name;
  final LatLng location;
  final List<String> materials;
  final Uri source;
  final String accessNote;

  Uri get googleMapsListing => Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '${location.latitude},${location.longitude}',
      });
}
