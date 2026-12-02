import '../../expenses/domain/expense.dart';
import 'fuel_log.dart';

class FuelCalculations {
  const FuelCalculations();

  double totalFuelCost(List<FuelLog> logs) =>
      logs.fold(0, (total, log) => total + log.total);

  double? averageConsumption(List<FuelLog> logs) {
    if (logs.length < 2) return null;

    final sorted = [...logs]..sort((a, b) => a.odometer.compareTo(b.odometer));
    var liters = 0.0;
    var distance = 0;

    for (var i = 1; i < sorted.length; i++) {
      final segment = sorted[i].odometer - sorted[i - 1].odometer;
      if (segment > 0) {
        liters += sorted[i].liters;
        distance += segment;
      }
    }

    if (distance == 0) return null;
    return liters / distance * 100;
  }

  double? costPerKilometer(
    List<FuelLog> logs,
    double additionalCosts,
  ) {
    if (logs.length < 2) return null;

    final sorted = [...logs]..sort((a, b) => a.odometer.compareTo(b.odometer));
    final distance = sorted.last.odometer - sorted.first.odometer;
    if (distance <= 0) return null;

    return (totalFuelCost(logs) + additionalCosts) / distance;
  }

  Map<DateTime, double> monthlyConsumption(List<FuelLog> logs) {
    final result = <DateTime, double>{};
    for (final log in logs) {
      final month = DateTime(log.date.year, log.date.month);
      result[month] = (result[month] ?? 0) + log.liters;
    }
    return Map<DateTime, double>.fromEntries(
      result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  Map<DateTime, double> monthlyFuelCost(List<FuelLog> logs) {
    final result = <DateTime, double>{};
    for (final log in logs) {
      final month = DateTime(log.date.year, log.date.month);
      result[month] = (result[month] ?? 0) + log.total;
    }
    return Map<DateTime, double>.fromEntries(
      result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  Map<String, double?> consumptionByVehicle(
    List<FuelLog> logs,
  ) {
    final grouped = <String, List<FuelLog>>{};
    for (final log in logs) {
      final key = log.vehicleName.isEmpty ? 'No vehicle' : log.vehicleName;
      grouped.putIfAbsent(key, () => []).add(log);
    }
    return {
      for (final entry in grouped.entries)
        entry.key: averageConsumption(entry.value),
    };
  }

  double totalExpenses(
    List<FuelLog> fuel,
    List<Expense> expenses,
  ) =>
      totalFuelCost(fuel) +
      expenses.fold(0, (total, expense) => total + expense.amount);

  Map<ExpenseCategory, double> expensesByCategory(List<Expense> expenses) {
    final result = <ExpenseCategory, double>{};
    for (final expense in expenses) {
      result[expense.category] =
          (result[expense.category] ?? 0) + expense.amount;
    }
    return result;
  }

  Map<DateTime, double> monthlyExpenses(List<Expense> expenses) {
    final result = <DateTime, double>{};
    for (final expense in expenses) {
      final month = DateTime(expense.date.year, expense.date.month);
      result[month] = (result[month] ?? 0) + expense.amount;
    }
    return Map<DateTime, double>.fromEntries(
      result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }
}
