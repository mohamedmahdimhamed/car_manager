import '../../expenses/domain/expense.dart';
import '../../fuel/domain/fuel_log.dart';
import '../../maintenance/domain/service_record.dart';
import '../../repairs/domain/repair.dart';
import '../../trips/domain/trip.dart';
import '../../vehicles/domain/vehicle.dart';

enum FleetAlertType {
  maintenance,
  insurance,
  inspection,
  unpaid,
  attention,
}

class FleetAlert {
  const FleetAlert({
    required this.type,
    required this.title,
    required this.detail,
    this.severity = 1,
  });

  final FleetAlertType type;
  final String title;
  final String detail;
  final int severity;
}

class VehicleOperatingCost {
  const VehicleOperatingCost({
    required this.vehicle,
    required this.maintenance,
    required this.repairs,
    required this.fuel,
    required this.expenses,
  });

  final Vehicle vehicle;
  final double maintenance;
  final double repairs;
  final double fuel;
  final double expenses;

  double get total => maintenance + repairs + fuel + expenses;
}

class FleetInsight {
  const FleetInsight({
    required this.title,
    required this.detail,
    required this.severity,
  });

  final String title;
  final String detail;
  final int severity;
}

class FleetSnapshot {
  const FleetSnapshot({
    required this.totalVehicles,
    required this.activeVehicles,
    required this.vehiclesUnderRepair,
    required this.maintenanceCost,
    required this.fuelCost,
    required this.monthlyExpenses,
    required this.totalRevenue,
    required this.unpaidInvoices,
    required this.monthlyCosts,
    required this.fuelByMonth,
    required this.categoryCosts,
    required this.vehicleOperatingCosts,
    required this.alerts,
    required this.insights,
  });

  final int totalVehicles;
  final int activeVehicles;
  final int vehiclesUnderRepair;
  final double maintenanceCost;
  final double fuelCost;
  final double monthlyExpenses;
  final double totalRevenue;
  final double unpaidInvoices;
  final Map<DateTime, double> monthlyCosts;
  final Map<DateTime, double> fuelByMonth;
  final Map<ExpenseCategory, double> categoryCosts;
  final List<VehicleOperatingCost> vehicleOperatingCosts;
  final List<FleetAlert> alerts;
  final List<FleetInsight> insights;
}

class BuildFleetSnapshot {
  const BuildFleetSnapshot();

  FleetSnapshot call({
    required List<Vehicle> vehicles,
    required List<FuelLog> fuel,
    required List<ServiceRecord> services,
    required List<Repair> repairs,
    required List<Expense> expenses,
    required List<Trip> trips,
    DateTime? now,
    DateTimeRangeFilter? range,
  }) {
    final n = now ?? DateTime.now();

    bool inRange(DateTime date) {
      if (range == null) return true;
      return !date.isBefore(range.start) &&
          !date.isAfter(range.end.add(const Duration(days: 1)));
    }

    final filteredVehicles = vehicles
        .where((vehicle) => vehicle.status != VehicleStatus.archived)
        .toList();
    final filteredFuel = fuel.where((item) => inRange(item.date)).toList();
    final filteredServices =
        services.where((item) => inRange(item.date)).toList();
    final filteredRepairs =
        repairs.where((item) => inRange(item.repairDate)).toList();
    final filteredExpenses =
        expenses.where((item) => inRange(item.date)).toList();
    final filteredTrips = trips.where((item) => inRange(item.date)).toList();

    final maintenanceCost =
        filteredServices.fold<double>(0, (total, item) => total + item.cost);
    final repairCost = filteredRepairs.fold<double>(
        0, (total, item) => total + item.finalCost);
    final fuelCost =
        filteredFuel.fold<double>(0, (total, item) => total + item.total);

    final monthlyStart = DateTime(n.year, n.month);
    final monthlyEnd = DateTime(n.year, n.month + 1);
    final monthlyExpenses = filteredExpenses
            .where((item) =>
                !item.date.isBefore(monthlyStart) &&
                item.date.isBefore(monthlyEnd))
            .fold<double>(0, (total, item) => total + item.amount) +
        filteredFuel
            .where((item) =>
                !item.date.isBefore(monthlyStart) &&
                item.date.isBefore(monthlyEnd))
            .fold<double>(0, (total, item) => total + item.total);

    final revenue = filteredTrips.fold<double>(
        0, (total, trip) => total + (trip.paid ? (trip.fee ?? 0) : 0));
    final unpaid = filteredTrips
        .where((trip) => trip.fee != null && !trip.paid)
        .fold<double>(0, (total, trip) => total + (trip.fee ?? 0));

    final monthlyCosts = <DateTime, double>{};
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(n.year, n.month - i);
      bool inMonth(DateTime date) {
        return date.year == month.year && date.month == month.month;
      }

      final cost = filteredFuel
              .where((item) => inMonth(item.date))
              .fold<double>(0, (total, item) => total + item.total) +
          filteredServices
              .where((item) => inMonth(item.date))
              .fold<double>(0, (total, item) => total + item.cost) +
          filteredRepairs
              .where((item) => inMonth(item.repairDate))
              .fold<double>(0, (total, item) => total + item.finalCost) +
          filteredExpenses
              .where((item) => inMonth(item.date))
              .fold<double>(0, (total, item) => total + item.amount);
      monthlyCosts[month] = cost;
    }

    final fuelByMonth = <DateTime, double>{};
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(n.year, n.month - i);
      final liters = filteredFuel
          .where((item) =>
              item.date.year == month.year && item.date.month == month.month)
          .fold<double>(0, (total, item) => total + item.liters);
      fuelByMonth[month] = liters;
    }

    final categoryCosts = <ExpenseCategory, double>{};
    for (final expense in filteredExpenses) {
      categoryCosts[expense.category] =
          (categoryCosts[expense.category] ?? 0) + expense.amount;
    }

    final operatingCosts = <VehicleOperatingCost>[];
    for (final vehicle in filteredVehicles) {
      final vehicleFuel = filteredFuel
          .where((item) =>
              item.vehicleId == vehicle.id ||
              item.vehicleName == vehicle.displayName)
          .fold<double>(0, (total, item) => total + item.total);
      final vehicleService =
          filteredServices.fold<double>(0, (total, item) => total + item.cost);
      final vehicleRepairs = filteredRepairs
          .where((item) =>
              item.registration == vehicle.registrationNumber ||
              item.vehicleName == vehicle.displayName)
          .fold<double>(0, (total, item) => total + item.finalCost);
      final vehicleExpenses = filteredExpenses
          .where((item) => item.vehicleId == vehicle.id)
          .fold<double>(0, (total, item) => total + item.amount);

      operatingCosts.add(VehicleOperatingCost(
        vehicle: vehicle,
        maintenance: vehicleService,
        repairs: vehicleRepairs,
        fuel: vehicleFuel,
        expenses: vehicleExpenses,
      ));
    }

    operatingCosts.sort((a, b) => b.total.compareTo(a.total));

    final alerts = <FleetAlert>[];
    for (final vehicle in filteredVehicles) {
      for (final document in vehicle.documents) {
        final expiration = document.expiration;
        if (expiration == null) continue;
        final days = expiration.difference(n).inDays;
        if (days < 0) {
          alerts.add(
            FleetAlert(
              type: document.type.toLowerCase().contains('insurance')
                  ? FleetAlertType.insurance
                  : FleetAlertType.inspection,
              title: '${vehicle.registrationNumber}: ${document.name} expired',
              detail: 'Expired ${_shortDate(expiration)}',
              severity: 3,
            ),
          );
        } else if (days <= 45) {
          alerts.add(
            FleetAlert(
              type: document.type.toLowerCase().contains('insurance')
                  ? FleetAlertType.insurance
                  : FleetAlertType.inspection,
              title:
                  '${vehicle.registrationNumber}: ${document.name} expires soon',
              detail: '$days days remaining',
              severity: days <= 15 ? 2 : 1,
            ),
          );
        }
      }

      if (vehicle.status == VehicleStatus.outOfService ||
          vehicle.status == VehicleStatus.maintenance) {
        alerts.add(
          FleetAlert(
            type: FleetAlertType.attention,
            title: '${vehicle.registrationNumber} requires attention',
            detail: vehicleStatusLabel(vehicle.status),
            severity: 2,
          ),
        );
      }
    }

    for (final service in filteredServices) {
      if (service.nextDate == null) continue;
      final days = service.nextDate!.difference(n).inDays;
      if (days >= 0 && days <= 30) {
        alerts.add(
          FleetAlert(
            type: FleetAlertType.maintenance,
            title: '${service.title} due soon',
            detail: 'Scheduled ${_shortDate(service.nextDate!)}',
            severity: days <= 7 ? 3 : 1,
          ),
        );
      }
    }

    if (unpaid > 0) {
      alerts.add(
        FleetAlert(
          type: FleetAlertType.unpaid,
          title: 'Unpaid invoices',
          detail: '${unpaid.toStringAsFixed(2)} outstanding',
          severity: 2,
        ),
      );
    }

    alerts.sort((a, b) => b.severity.compareTo(a.severity));

    final insights = <FleetInsight>[];
    if (operatingCosts.isNotEmpty) {
      final expensive = operatingCosts.first;
      if (expensive.total > 0) {
        insights.add(
          FleetInsight(
            title: 'Highest operating cost',
            detail:
                '${expensive.vehicle.registrationNumber} · ${expensive.total.toStringAsFixed(2)}',
            severity: 2,
          ),
        );
      }
    }

    if (maintenanceCost > 0) {
      insights.add(
        FleetInsight(
          title: 'Maintenance cost per vehicle',
          detail:
              '${(maintenanceCost / (filteredVehicles.isEmpty ? 1 : filteredVehicles.length)).toStringAsFixed(2)} average',
          severity: 1,
        ),
      );
    }

    if (filteredFuel.length >= 4) {
      final sorted = [...filteredFuel]
        ..sort((a, b) => a.date.compareTo(b.date));
      final split = (sorted.length / 2).floor();
      if (split > 0) {
        final older = sorted
            .take(split)
            .fold<double>(0, (sum, item) => sum + item.liters);
        final recent = sorted
            .skip(split)
            .fold<double>(0, (sum, item) => sum + item.liters);
        if (older > 0 && recent > older * 1.15) {
          insights.add(
            FleetInsight(
              title: 'Fuel consumption increasing',
              detail: 'Recent refueling volume is above the earlier period',
              severity: 2,
            ),
          );
        }
      }
    }

    return FleetSnapshot(
      totalVehicles: filteredVehicles.length,
      activeVehicles: filteredVehicles
          .where((item) => item.status == VehicleStatus.active)
          .length,
      vehiclesUnderRepair: filteredVehicles
          .where((item) => item.status == VehicleStatus.maintenance)
          .length,
      maintenanceCost: maintenanceCost + repairCost,
      fuelCost: fuelCost,
      monthlyExpenses: monthlyExpenses,
      totalRevenue: revenue,
      unpaidInvoices: unpaid,
      monthlyCosts: monthlyCosts,
      fuelByMonth: fuelByMonth,
      categoryCosts: categoryCosts,
      vehicleOperatingCosts: operatingCosts,
      alerts: alerts,
      insights: insights,
    );
  }

  static String _shortDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class DateTimeRangeFilter {
  const DateTimeRangeFilter(this.start, this.end);
  final DateTime start;
  final DateTime end;
}
