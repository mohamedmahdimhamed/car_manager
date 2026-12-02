import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../l10n/app_localizations.dart';
import '../data/osm_trip_map_service.dart';

class TripMapResult {
  const TripMapResult({
    required this.from,
    required this.to,
    required this.distanceKm,
  });

  final String from;
  final String to;
  final double distanceKm;
}

class TripMapPickerPage extends StatefulWidget {
  const TripMapPickerPage({super.key});

  @override
  State<TripMapPickerPage> createState() => _TripMapPickerPageState();
}

class _TripMapPickerPageState extends State<TripMapPickerPage> {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _service = OSMTripMapService();
  String _activePoint = 'from';
  OSMPlace? _from;
  OSMPlace? _to;
  OSMRoute? _route;
  List<OSMPlace> _results = [];
  bool _searching = false;
  bool _routing = false;
  bool _hasSearched = false;
  DateTime? _lastSearchAt;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    _service.close();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty || _searching) return;
    setState(() {
      _searching = true;
      _error = null;
      _hasSearched = true;
      _results = [];
    });
    try {
      final lastSearch = _lastSearchAt;
      if (lastSearch != null) {
        final wait =
            const Duration(seconds: 1) - DateTime.now().difference(lastSearch);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }
      _lastSearchAt = DateTime.now();
      final results = await _service.search(query);
      if (!mounted) return;
      setState(() => _results = results);
    } on OSMMapException {
      if (mounted) {
        setState(() {
          _error = _errorMessage();
          _hasSearched = false;
        });
      }
    } on FormatException {
      if (mounted) {
        setState(() {
          _error = _errorMessage();
          _hasSearched = false;
        });
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  String _errorMessage() => AppLocalizations.of(context).mapServiceUnavailable;

  void _selectPoint(OSMPlace place) {
    setState(() {
      if (_activePoint == 'from') {
        _from = place;
      } else {
        _to = place;
      }
      _route = null;
      _error = null;
      _results = [];
      _hasSearched = false;
    });
    _mapController.move(place.point, 13);
  }

  void _selectMapPoint(LatLng point) {
    final place = OSMPlace(
      name:
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
      point: point,
    );
    setState(() {
      if (_activePoint == 'from') {
        _from = place;
      } else {
        _to = place;
      }
      _route = null;
      _error = null;
      _results = [];
      _hasSearched = false;
    });
  }

  Future<void> _calculateRoute() async {
    final from = _from;
    final to = _to;
    if (from == null || to == null) {
      setState(() => _error = AppLocalizations.of(context).selectBothPoints);
      return;
    }
    setState(() {
      _routing = true;
      _error = null;
    });
    try {
      final route = await _service.route(from.point, to.point);
      if (mounted) {
        setState(() => _route = route);
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: route.points,
            padding: const EdgeInsets.all(48),
          ),
        );
      }
    } on OSMMapException {
      if (mounted) setState(() => _error = _errorMessage());
    } on FormatException {
      if (mounted) setState(() => _error = _errorMessage());
    } finally {
      if (mounted) setState(() => _routing = false);
    }
  }

  void _useDistance() {
    final route = _route;
    final from = _from;
    final to = _to;
    if (route == null || from == null || to == null) return;
    Navigator.pop(
      context,
      TripMapResult(
        from: from.name,
        to: to.name,
        distanceKm: route.distanceKm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final markers = <Marker>[
      if (_from case final from?)
        Marker(
          point: from.point,
          width: 44,
          height: 44,
          child: Icon(Icons.location_on, color: colors.primary, size: 38),
        ),
      if (_to case final to?)
        Marker(
          point: to.point,
          width: 44,
          height: 44,
          child: Icon(Icons.location_on, color: colors.tertiary, size: 38),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calculateDistanceOnMap),
        actions: [
          TextButton(
            onPressed: _route == null ? null : _useDistance,
            child: Text(l10n.useRouteDistance),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'from',
                        icon: const Icon(Icons.trip_origin),
                        label: Text(l10n.startingPoint),
                      ),
                      ButtonSegment(
                        value: 'to',
                        icon: const Icon(Icons.place_outlined),
                        label: Text(l10n.destinationPoint),
                      ),
                    ],
                    selected: {_activePoint},
                    onSelectionChanged: _routing
                        ? null
                        : (value) => setState(() => _activePoint = value.first),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.mapPickerHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                          enabled: !_searching && !_routing,
                          decoration: InputDecoration(
                            hintText: l10n.searchPlace,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: l10n.search,
                        onPressed: _searching || _routing ? null : _search,
                        icon: _searching
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.search),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      style: TextStyle(color: colors.error),
                    ),
                  ],
                  if (_results.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            final place = _results[index];
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.place_outlined),
                              title: Text(
                                place.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap:
                                  _routing ? null : () => _selectPoint(place),
                            );
                          },
                        ),
                      ),
                    ),
                  if (_hasSearched && !_searching && _results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.noPlacesFound,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 4),
                  _PointSummary(
                    label: l10n.startingPoint,
                    place: _from,
                    color: colors.primary,
                  ),
                  _PointSummary(
                    label: l10n.destinationPoint,
                    place: _to,
                    color: colors.tertiary,
                  ),
                  if (_route case final route?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.calculatedRoadDistance(
                          route.distanceKm.toStringAsFixed(1),
                        ),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: colors.primary),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter:
                          _from?.point ?? _to?.point ?? const LatLng(20, 0),
                      initialZoom: _from == null && _to == null ? 2 : 12,
                      onTap: _routing
                          ? null
                          : (_, point) => _selectMapPoint(point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.car_manager',
                      ),
                      if (_route case final route?)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: route.points,
                              color: colors.primary,
                              strokeWidth: 5,
                            ),
                          ],
                        ),
                      MarkerLayer(markers: markers),
                    ],
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '© OpenStreetMap contributors · OSRM',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _routing
                      ? null
                      : _route == null
                          ? _calculateRoute
                          : _useDistance,
                  icon: _routing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(_route == null ? Icons.route : Icons.check),
                  label: Text(
                    _routing
                        ? l10n.calculatingRoute
                        : _route == null
                            ? l10n.calculateRoadDistance
                            : l10n.useRouteDistance,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointSummary extends StatelessWidget {
  const _PointSummary({
    required this.label,
    required this.place,
    required this.color,
  });

  final String label;
  final OSMPlace? place;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.circle, size: 9, color: color),
          const SizedBox(width: 8),
          Text('$label: ', style: Theme.of(context).textTheme.labelLarge),
          Expanded(
            child: Text(
              place?.name ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
