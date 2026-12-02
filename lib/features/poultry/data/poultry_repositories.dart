import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/local_crud_repository.dart';
import '../domain/poultry_records.dart';

class PoultryBatchRepository extends LocalCrudRepository<PoultryBatch> {
  PoultryBatchRepository(SharedPreferences preferences)
      : super(preferences, 'poultry_batches', _from, _to);

  static PoultryBatch _from(Map<String, dynamic> value) => PoultryBatch(
        id: value['id'] as String,
        name: value['name'] as String,
        startDate: DateTime.parse(value['startDate'] as String),
        initialBirds: value['initialBirds'] as int,
        closedAt: value['closedAt'] == null
            ? null
            : DateTime.parse(value['closedAt'] as String),
        notes: value['notes'] as String? ?? '',
      );

  static Map<String, dynamic> _to(PoultryBatch value) => {
        'id': value.id,
        'name': value.name,
        'startDate': value.startDate.toIso8601String(),
        'initialBirds': value.initialBirds,
        'closedAt': value.closedAt?.toIso8601String(),
        'notes': value.notes,
      };
}

class PoultryCostRepository extends LocalCrudRepository<PoultryCost> {
  PoultryCostRepository(SharedPreferences preferences)
      : super(preferences, 'poultry_costs', _from, _to);

  static PoultryCost _from(Map<String, dynamic> value) => PoultryCost(
        id: value['id'] as String,
        date: DateTime.parse(value['date'] as String),
        type: PoultryCostType.values.firstWhere(
          (type) => type.name == value['type'],
          orElse: () => PoultryCostType.feed,
        ),
        quantity: (value['quantity'] as num).toDouble(),
        unitPrice: (value['unitPrice'] as num).toDouble(),
        batchId: value['batchId'] as String? ?? '',
        name: value['name'] as String? ?? '',
        disease: value['disease'] as String? ?? '',
      );

  static Map<String, dynamic> _to(PoultryCost value) => {
        'id': value.id,
        'date': value.date.toIso8601String(),
        'type': value.type.name,
        'quantity': value.quantity,
        'unitPrice': value.unitPrice,
        'batchId': value.batchId,
        'name': value.name,
        'disease': value.disease,
      };
}

class PoultrySaleRepository extends LocalCrudRepository<PoultrySale> {
  PoultrySaleRepository(SharedPreferences preferences)
      : super(preferences, 'poultry_sales', _from, _to);

  static PoultrySale _from(Map<String, dynamic> value) => PoultrySale(
        id: value['id'] as String,
        date: DateTime.parse(value['date'] as String),
        clientName: value['clientName'] as String,
        phone: value['phone'] as String? ?? '',
        weightKg: (value['weightKg'] as num).toDouble(),
        pricePerKg: (value['pricePerKg'] as num).toDouble(),
        paid: value['paid'] as bool? ?? false,
        batchId: value['batchId'] as String? ?? '',
      );

  static Map<String, dynamic> _to(PoultrySale value) => {
        'id': value.id,
        'date': value.date.toIso8601String(),
        'clientName': value.clientName,
        'phone': value.phone,
        'weightKg': value.weightKg,
        'pricePerKg': value.pricePerKg,
        'paid': value.paid,
        'batchId': value.batchId,
      };
}

class PoultryMortalityRepository extends LocalCrudRepository<PoultryMortality> {
  PoultryMortalityRepository(SharedPreferences preferences)
      : super(preferences, 'poultry_mortalities', _from, _to);

  static PoultryMortality _from(Map<String, dynamic> value) => PoultryMortality(
        id: value['id'] as String,
        date: DateTime.parse(value['date'] as String),
        batchId: value['batchId'] as String,
        count: value['count'] as int,
        notes: value['notes'] as String? ?? '',
      );

  static Map<String, dynamic> _to(PoultryMortality value) => {
        'id': value.id,
        'date': value.date.toIso8601String(),
        'batchId': value.batchId,
        'count': value.count,
        'notes': value.notes,
      };
}
