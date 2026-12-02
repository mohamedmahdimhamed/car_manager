import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/domain/crud.dart';
import '../domain/vehicle.dart';

class VehicleRepository extends CrudRepository<Vehicle> {
  VehicleRepository(this._preferences) : _key = 'vehicles';

  final SharedPreferences _preferences;
  final String _key;

  List<Vehicle> _read() {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .map((item) => _vehicleFromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _write(List<Vehicle> vehicles) async {
    await _preferences.setString(
      _key,
      jsonEncode(vehicles.map(_vehicleToMap).toList()),
    );
  }

  @override
  Future<List<Vehicle>> getAll() async => _read();

  @override
  Future<void> save(Vehicle item) async {
    final vehicles = _read();
    final index = vehicles.indexWhere((vehicle) => vehicle.id == item.id);
    if (index >= 0) {
      vehicles[index] = item;
    } else {
      vehicles.add(item);
    }
    await _write(vehicles);
  }

  @override
  Future<void> delete(String id) async {
    await _write(_read()..removeWhere((vehicle) => vehicle.id == id));
  }

  Future<void> archive(String id) async {
    final vehicles = _read();
    final index = vehicles.indexWhere((vehicle) => vehicle.id == id);
    if (index < 0) return;
    vehicles[index] = vehicles[index].copyWith(status: VehicleStatus.archived);
    await _write(vehicles);
  }
}

Vehicle _vehicleFromMap(Map<String, dynamic> map) {
  VehicleDocument documentFromMap(Map<String, dynamic> document) =>
      VehicleDocument(
        type: document['type'] as String,
        name: document['name'] as String,
        number: document['number'] as String? ?? '',
        expiration: document['expiration'] == null
            ? null
            : DateTime.parse(document['expiration'] as String),
        filePath: document['filePath'] as String?,
      );

  return Vehicle(
    id: map['id'] as String,
    registrationNumber: map['registrationNumber'] as String,
    brand: map['brand'] as String,
    model: map['model'] as String,
    manufacturingYear: (map['manufacturingYear'] as num).toInt(),
    category: map['category'] as String,
    vin: map['vin'] as String,
    color: map['color'] as String,
    fuelType: FuelType.values.byName(map['fuelType'] as String),
    currentMileage: (map['currentMileage'] as num).toInt(),
    status: VehicleStatus.values.byName(map['status'] as String),
    engineCapacity: (map['engineCapacity'] as num?)?.toDouble(),
    horsepower: (map['horsepower'] as num?)?.toInt(),
    transmission: TransmissionType.values.byName(map['transmission'] as String),
    maximumAuthorizedWeight:
        (map['maximumAuthorizedWeight'] as num?)?.toDouble(),
    emptyWeight: (map['emptyWeight'] as num?)?.toDouble(),
    seats: (map['seats'] as num?)?.toInt(),
    fuelTankCapacity: (map['fuelTankCapacity'] as num?)?.toDouble(),
    documents: ((map['documents'] as List? ?? const []))
        .map((item) => documentFromMap(Map<String, dynamic>.from(item as Map)))
        .toList(),
    notes: map['notes'] as String? ?? '',
  );
}

Map<String, dynamic> _vehicleToMap(Vehicle vehicle) => {
      'id': vehicle.id,
      'registrationNumber': vehicle.registrationNumber,
      'brand': vehicle.brand,
      'model': vehicle.model,
      'manufacturingYear': vehicle.manufacturingYear,
      'category': vehicle.category,
      'vin': vehicle.vin,
      'color': vehicle.color,
      'fuelType': vehicle.fuelType.name,
      'currentMileage': vehicle.currentMileage,
      'status': vehicle.status.name,
      'engineCapacity': vehicle.engineCapacity,
      'horsepower': vehicle.horsepower,
      'transmission': vehicle.transmission.name,
      'maximumAuthorizedWeight': vehicle.maximumAuthorizedWeight,
      'emptyWeight': vehicle.emptyWeight,
      'seats': vehicle.seats,
      'fuelTankCapacity': vehicle.fuelTankCapacity,
      'documents': vehicle.documents
          .map((document) => {
                'type': document.type,
                'name': document.name,
                'number': document.number,
                'expiration': document.expiration?.toIso8601String(),
                'filePath': document.filePath,
              })
          .toList(),
      'notes': vehicle.notes,
    };
