import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/domain/crud.dart';
import '../domain/repair.dart';

class RepairRepository extends CrudRepository<Repair> {
  RepairRepository(this._preferences) : _key = 'repairs';

  final SharedPreferences _preferences;
  final String _key;

  List<Repair> _read() {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return _repairFromMap(map);
    }).toList();
  }

  Future<void> _write(List<Repair> repairs) async {
    await _preferences.setString(
      _key,
      jsonEncode(repairs.map(_repairToMap).toList()),
    );
  }

  @override
  Future<List<Repair>> getAll() async {
    final repairs = _read();
    repairs.sort((a, b) => b.repairDate.compareTo(a.repairDate));
    return repairs;
  }

  @override
  Future<void> save(Repair item) async {
    final repairs = _read();
    final index = repairs.indexWhere((repair) => repair.id == item.id);
    if (index >= 0) {
      repairs[index] = item;
    } else {
      repairs.add(item);
    }
    await _write(repairs);
  }

  @override
  Future<void> delete(String id) async {
    await _write(_read()..removeWhere((repair) => repair.id == id));
  }

  Future<List<Repair>> search({
    String? query,
    RepairCategory? category,
    RepairStatus? status,
    String? vehicle,
  }) async {
    var repairs = _read();

    if (category != null) {
      repairs = repairs.where((item) => item.category == category).toList();
    }
    if (status != null) {
      repairs = repairs.where((item) => item.status == status).toList();
    }
    if (vehicle != null && vehicle.trim().isNotEmpty) {
      final value = vehicle.toLowerCase().trim();
      repairs = repairs
          .where((item) =>
              item.vehicleName.toLowerCase().contains(value) ||
              item.registration.toLowerCase().contains(value))
          .toList();
    }
    if (query != null && query.trim().isNotEmpty) {
      final value = query.toLowerCase().trim();
      repairs = repairs
          .where((item) =>
              item.problem.toLowerCase().contains(value) ||
              item.diagnosis.toLowerCase().contains(value) ||
              item.technicianName.toLowerCase().contains(value) ||
              item.registration.toLowerCase().contains(value))
          .toList();
    }

    repairs.sort((a, b) => b.repairDate.compareTo(a.repairDate));
    return repairs;
  }
}

Repair _repairFromMap(Map<String, dynamic> map) {
  RepairMaterial materialFromMap(Map<String, dynamic> material) =>
      RepairMaterial(
        id: material['id'] as String,
        commonName: material['commonName'] as String,
        technicalName: material['technicalName'] as String,
        reference: material['reference'] as String,
        brand: material['brand'] as String,
        quantity: (material['quantity'] as num).toInt(),
        unitPrice: (material['unitPrice'] as num).toDouble(),
        supplier: material['supplier'] as String,
        warranty: material['warranty'] as String,
      );

  return Repair(
    id: map['id'] as String,
    vehicleName: map['vehicleName'] as String,
    registration: map['registration'] as String,
    category: RepairCategory.values.byName(map['category'] as String),
    repairDate: DateTime.parse(map['repairDate'] as String),
    mileage: (map['mileage'] as num).toInt(),
    problem: map['problem'] as String,
    diagnosis: map['diagnosis'] as String,
    status: RepairStatus.values.byName(map['status'] as String),
    technicianName: map['technicianName'] as String,
    technicianContact: map['technicianContact'] as String,
    workDescription: map['workDescription'] as String,
    laborDurationHours: (map['laborDurationHours'] as num).toDouble(),
    hourlyRate: (map['hourlyRate'] as num).toDouble(),
    materials: ((map['materials'] as List? ?? const []))
        .map((item) => materialFromMap(Map<String, dynamic>.from(item as Map)))
        .toList(),
    additionalExpenses: (map['additionalExpenses'] as num).toDouble(),
    discount: (map['discount'] as num).toDouble(),
    taxPercent: (map['taxPercent'] as num).toDouble(),
    paymentStatus:
        RepairPaymentStatus.values.byName(map['paymentStatus'] as String),
    notes: map['notes'] as String,
    nextMaintenanceDate: map['nextMaintenanceDate'] == null
        ? null
        : DateTime.parse(map['nextMaintenanceDate'] as String),
    beforePhotos: List<String>.from(map['beforePhotos'] ?? const []),
    afterPhotos: List<String>.from(map['afterPhotos'] ?? const []),
    documents: List<String>.from(map['documents'] ?? const []),
  );
}

Map<String, dynamic> _repairToMap(Repair repair) => {
      'id': repair.id,
      'vehicleName': repair.vehicleName,
      'registration': repair.registration,
      'category': repair.category.name,
      'repairDate': repair.repairDate.toIso8601String(),
      'mileage': repair.mileage,
      'problem': repair.problem,
      'diagnosis': repair.diagnosis,
      'status': repair.status.name,
      'technicianName': repair.technicianName,
      'technicianContact': repair.technicianContact,
      'workDescription': repair.workDescription,
      'laborDurationHours': repair.laborDurationHours,
      'hourlyRate': repair.hourlyRate,
      'materials': repair.materials
          .map((material) => {
                'id': material.id,
                'commonName': material.commonName,
                'technicalName': material.technicalName,
                'reference': material.reference,
                'brand': material.brand,
                'quantity': material.quantity,
                'unitPrice': material.unitPrice,
                'supplier': material.supplier,
                'warranty': material.warranty,
              })
          .toList(),
      'additionalExpenses': repair.additionalExpenses,
      'discount': repair.discount,
      'taxPercent': repair.taxPercent,
      'paymentStatus': repair.paymentStatus.name,
      'notes': repair.notes,
      'nextMaintenanceDate': repair.nextMaintenanceDate?.toIso8601String(),
      'beforePhotos': repair.beforePhotos,
      'afterPhotos': repair.afterPhotos,
      'documents': repair.documents,
    };
