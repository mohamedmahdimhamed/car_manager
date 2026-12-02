import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:car_manager/features/trips/data/osm_trip_map_service.dart';

void main() {
  test('place search parses Nominatim coordinates and display names', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'nominatim.openstreetmap.org');
      expect(request.url.queryParameters['q'], 'Algiers');
      expect(request.headers['user-agent'], 'CarManager/1.0');
      return http.Response(
        jsonEncode([
          {
            'display_name': 'Algiers, Algeria',
            'lat': '36.7538',
            'lon': '3.0588',
          },
        ]),
        200,
      );
    });
    final service = OSMTripMapService(client: client);

    final places = await service.search('Algiers');

    expect(places.single.name, 'Algiers, Algeria');
    expect(places.single.point.latitude, 36.7538);
    expect(places.single.point.longitude, 3.0588);
    service.close();
  });

  test('road route converts GeoJSON coordinates and meters to kilometers',
      () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'router.project-osrm.org');
      expect(request.url.path, contains('route/v1/driving'));
      expect(
        request.url.pathSegments.last,
        '3.100000,36.700000;3.200000,36.800000',
      );
      return http.Response(
        jsonEncode({
          'code': 'Ok',
          'routes': [
            {
              'distance': 12500,
              'geometry': {
                'coordinates': [
                  [3.1, 36.7],
                  [3.2, 36.8],
                ],
              },
            },
          ],
        }),
        200,
      );
    });
    final service = OSMTripMapService(client: client);

    final route = await service.route(
      const LatLng(36.7, 3.1),
      const LatLng(36.8, 3.2),
    );

    expect(route.distanceKm, 12.5);
    expect(route.points, [const LatLng(36.7, 3.1), const LatLng(36.8, 3.2)]);
    service.close();
  });
}
