import 'vehicle.dart';

class VehicleCalculations {
  const VehicleCalculations();

  List<VehicleAlert> documentAlerts(
    List<Vehicle> vehicles,
    DateTime now,
  ) {
    final alerts = <VehicleAlert>[];

    for (final vehicle in vehicles) {
      for (final document in vehicle.documents) {
        final expiration = document.expiration;
        if (expiration == null) continue;

        final days = expiration.difference(now).inDays;
        VehicleAlertSeverity? severity;
        if (days < 0) {
          severity = VehicleAlertSeverity.expired;
        } else if (days <= 30) {
          severity = VehicleAlertSeverity.critical;
        } else if (days <= 60) {
          severity = VehicleAlertSeverity.warning;
        }

        if (severity != null) {
          alerts.add(VehicleAlert(
            vehicle: vehicle,
            document: document,
            severity: severity,
          ));
        }
      }
    }

    final severityOrder = {
      VehicleAlertSeverity.expired: 0,
      VehicleAlertSeverity.critical: 1,
      VehicleAlertSeverity.warning: 2,
    };
    alerts.sort((a, b) {
      final severity =
          severityOrder[a.severity]!.compareTo(severityOrder[b.severity]!);
      if (severity != 0) return severity;
      return (a.document.expiration ?? now)
          .compareTo(b.document.expiration ?? now);
    });
    return alerts;
  }

  int countByStatus(List<Vehicle> vehicles, VehicleStatus status) =>
      vehicles.where((vehicle) => vehicle.status == status).length;

  List<Vehicle> searchAndFilter(
    List<Vehicle> vehicles, {
    String query = '',
    VehicleStatus? status,
    FuelType? fuelType,
    String? category,
  }) {
    var results = vehicles.where((vehicle) => !vehicle.isArchived).toList();

    if (status != null) {
      results = results.where((vehicle) => vehicle.status == status).toList();
    }
    if (fuelType != null) {
      results =
          results.where((vehicle) => vehicle.fuelType == fuelType).toList();
    }
    if (category != null && category.trim().isNotEmpty) {
      final value = category.toLowerCase().trim();
      results = results
          .where((vehicle) => vehicle.category.toLowerCase().contains(value))
          .toList();
    }
    if (query.trim().isNotEmpty) {
      final value = query.toLowerCase().trim();
      results = results
          .where((vehicle) =>
              vehicle.registrationNumber.toLowerCase().contains(value) ||
              vehicle.brand.toLowerCase().contains(value) ||
              vehicle.model.toLowerCase().contains(value) ||
              vehicle.vin.toLowerCase().contains(value))
          .toList();
    }

    results.sort((a, b) => a.displayName.compareTo(b.displayName));
    return results;
  }
}
