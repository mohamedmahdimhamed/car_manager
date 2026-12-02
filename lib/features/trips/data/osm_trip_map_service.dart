import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OSMMapException implements Exception {
  const OSMMapException();
}

class OSMPlace {
  const OSMPlace({required this.name, required this.point});

  final String name;
  final LatLng point;
}

class OSMRoute {
  const OSMRoute({required this.distanceMeters, required this.points});

  final double distanceMeters;
  final List<LatLng> points;

  double get distanceKm => distanceMeters / 1000;
}

class OSMTripMapService {
  OSMTripMapService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<OSMPlace>> search(String query) async {
    final response = await _get(
      Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': query,
        'format': 'jsonv2',
        'limit': '6',
      }),
    );
    final results = jsonDecode(response.body);
    if (results is! List) throw const FormatException('Invalid place results');

    return [
      for (final result in results)
        if (result is Map<String, dynamic>)
          OSMPlace(
            name: result['display_name'] as String,
            point: LatLng(
              double.parse(result['lat'] as String),
              double.parse(result['lon'] as String),
            ),
          ),
    ];
  }

  Future<OSMRoute> route(LatLng from, LatLng to) async {
    final coordinates =
        '${_coordinate(from.longitude)},${_coordinate(from.latitude)};'
        '${_coordinate(to.longitude)},${_coordinate(to.latitude)}';
    final response = await _get(
      Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/$coordinates'
        '?overview=full&geometries=geojson&steps=false',
      ),
    );
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> || data['code'] != 'Ok') {
      throw const OSMMapException();
    }

    final routes = data['routes'];
    if (routes is! List || routes.isEmpty || routes.first is! Map) {
      throw const OSMMapException();
    }
    final route = Map<String, dynamic>.from(routes.first as Map);
    final distance = route['distance'];
    final geometry = route['geometry'];
    if (distance is! num ||
        geometry is! Map ||
        geometry['coordinates'] is! List) {
      throw const FormatException('Invalid route response');
    }

    final coordinatesList = geometry['coordinates'] as List;
    final points = <LatLng>[
      for (final coordinate in coordinatesList)
        if (coordinate is List &&
            coordinate.length >= 2 &&
            coordinate[0] is num &&
            coordinate[1] is num)
          LatLng(
            (coordinate[1] as num).toDouble(),
            (coordinate[0] as num).toDouble(),
          ),
    ];
    if (points.length < 2) {
      throw const FormatException('Invalid route geometry');
    }
    return OSMRoute(distanceMeters: distance.toDouble(), points: points);
  }

  Future<http.Response> _get(Uri uri) async {
    late final http.Response response;
    try {
      response = await _client.get(
        uri,
        headers: const {'User-Agent': 'CarManager/1.0'},
      ).timeout(const Duration(seconds: 20));
    } on http.ClientException {
      throw const OSMMapException();
    } on TimeoutException {
      throw const OSMMapException();
    }
    if (response.statusCode != 200) throw const OSMMapException();
    return response;
  }

  String _coordinate(double value) => value.toStringAsFixed(6);

  void close() => _client.close();
}
