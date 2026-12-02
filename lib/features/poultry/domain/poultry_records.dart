import '../../../core/domain/crud.dart';

class PoultryBatch implements Entity {
  const PoultryBatch({
    required this.id,
    required this.name,
    required this.startDate,
    required this.initialBirds,
    this.closedAt,
    this.notes = '',
  });

  @override
  final String id;
  final String name;
  final DateTime startDate;
  final int initialBirds;
  final DateTime? closedAt;
  final String notes;

  int get durationInDays {
    final end = closedAt ?? DateTime.now();
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return endDay.difference(startDay).inDays + 1;
  }

  int get ageInDays {
    return durationInDays;
  }

  bool get isActive => closedAt == null;
  bool get hasValidCycleDuration =>
      closedAt == null || (durationInDays >= 38 && durationInDays <= 70);
  bool get isInSaleWindow => isActive && ageInDays >= 38 && ageInDays <= 70;
  bool get isOverdue => isActive && ageInDays > 70;
}

enum PoultryCostType { feed, water, gas, medicine, bedding }

class PoultryCost implements Entity {
  const PoultryCost({
    required this.id,
    required this.date,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    this.batchId = '',
    this.name = '',
    this.disease = '',
  });

  @override
  final String id;
  final DateTime date;
  final PoultryCostType type;
  final double quantity;
  final double unitPrice;
  final String batchId;
  final String name;
  final String disease;

  double get total => quantity * unitPrice;
}

class PoultrySale implements Entity {
  const PoultrySale({
    required this.id,
    required this.date,
    required this.clientName,
    required this.phone,
    required this.weightKg,
    required this.pricePerKg,
    required this.paid,
    this.batchId = '',
  });

  @override
  final String id;
  final DateTime date;
  final String clientName;
  final String phone;
  final double weightKg;
  final double pricePerKg;
  final bool paid;
  final String batchId;

  double get total => weightKg * pricePerKg;
}

class PoultryMortality implements Entity {
  const PoultryMortality({
    required this.id,
    required this.date,
    required this.batchId,
    required this.count,
    this.notes = '',
  });

  @override
  final String id;
  final DateTime date;
  final String batchId;
  final int count;
  final String notes;
}
