import 'repair.dart';

class RepairCalculations {
  const RepairCalculations();

  double totalFor(List<Repair> repairs) =>
      repairs.fold(0, (total, repair) => total + repair.finalCost);

  double outstandingFor(List<Repair> repairs) => repairs
      .where((repair) => repair.paymentStatus != RepairPaymentStatus.paid)
      .fold(0, (total, repair) => total + repair.finalCost);

  int countByStatus(List<Repair> repairs, RepairStatus status) =>
      repairs.where((repair) => repair.status == status).length;

  Map<RepairCategory, double> totalsByCategory(List<Repair> repairs) {
    final mechanical = repairs
        .where((repair) => repair.category == RepairCategory.mechanical)
        .fold<double>(0, (total, repair) => total + repair.finalCost);
    final electrical = repairs
        .where((repair) => repair.category == RepairCategory.electrical)
        .fold<double>(0, (total, repair) => total + repair.finalCost);
    return {
      RepairCategory.mechanical: mechanical,
      RepairCategory.electrical: electrical,
    };
  }

  List<Repair> historyFor(List<Repair> repairs, String vehicleName) {
    final results = repairs
        .where((repair) =>
            repair.vehicleName.toLowerCase() == vehicleName.toLowerCase() ||
            repair.registration.toLowerCase() == vehicleName.toLowerCase())
        .toList()
      ..sort((a, b) => b.repairDate.compareTo(a.repairDate));
    return results;
  }
}
