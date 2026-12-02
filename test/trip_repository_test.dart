import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:car_manager/features/clients/domain/client.dart';
import 'package:car_manager/features/dashboard/domain/insights.dart';
import 'package:car_manager/features/drivers/domain/driver.dart';
import 'package:car_manager/features/fuel/domain/fuel_log.dart';
import 'package:car_manager/features/maintenance/domain/service_record.dart';
import 'package:car_manager/features/trips/data/trip_repository.dart';
import 'package:car_manager/features/trips/domain/trip.dart';
import 'package:car_manager/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('trip repository preserves manual client names and reads older trips',
      () async {
    SharedPreferences.setMockInitialValues({
      'trips': jsonEncode([
        {
          'id': 'existing',
          'date': '2026-11-27T00:00:00.000',
          'from': 'Algiers',
          'to': 'Blida',
          'km': 45,
          'driver': '',
          'client': null,
          'fee': null,
          'paid': false,
        },
      ]),
    });
    final preferences = await SharedPreferences.getInstance();
    final repository = TripRepository(preferences);

    final oldTrip = (await repository.getAll()).single;
    expect(oldTrip.clientName, isNull);

    await repository.save(
      Trip(
        id: 'manual-client',
        date: DateTime(2026, 11, 27),
        from: 'Algiers',
        to: 'Blida',
        distanceKm: 45,
        driver: '',
        clientName: 'Acme Transport',
      ),
    );

    final savedTrips = await TripRepository(preferences).getAll();
    expect(savedTrips.last.clientName, 'Acme Transport');
    expect(savedTrips.last.clientId, isNull);
  });

  test('manual client names are grouped in client trip insights', () {
    final insights = BuildInsights()(
      fuel: const <FuelLog>[],
      trips: [
        Trip(
          id: 'manual-client',
          date: DateTime(2026, 11, 27),
          from: 'Algiers',
          to: 'Blida',
          distanceKm: 45,
          driver: '',
          clientName: 'Acme Transport',
        ),
      ],
      service: const <ServiceRecord>[],
      drivers: const <Driver>[],
      clients: const <Client>[],
      now: DateTime(2026, 11, 27),
    );

    expect(insights.clientStats.single.name, 'Acme Transport');
    expect(insights.clientStats.single.trips, 1);
  });

  test('new client and trip labels are translated in all supported locales',
      () {
    final locales = [
      lookupAppLocalizations(const Locale('en')),
      lookupAppLocalizations(const Locale('fr')),
      lookupAppLocalizations(const Locale('ar')),
    ];

    for (final localization in locales) {
      expect(localization.allClients, isNotEmpty);
      expect(localization.filterByClient, isNotEmpty);
      expect(localization.noTripsForSelectedClient, isNotEmpty);
      expect(localization.calculateDistanceOnMap, isNotEmpty);
      expect(localization.startingPoint, isNotEmpty);
      expect(localization.destinationPoint, isNotEmpty);
      expect(localization.calculateRoadDistance, isNotEmpty);
      expect(localization.mapServiceUnavailable, isNotEmpty);
      expect(localization.repairs, isNotEmpty);
      expect(localization.vehicles, isNotEmpty);
      expect(localization.expenses, isNotEmpty);
      expect(localization.dashboard, isNotEmpty);
      expect(localization.customers, isNotEmpty);
    }
  });
}
