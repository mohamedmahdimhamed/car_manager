import '../../../core/domain/crud.dart';

enum VehicleStatus { active, maintenance, outOfService, archived }

enum FuelType { petrol, diesel, hybrid, electric, lpg, other }

enum TransmissionType { manual, automatic, cvt, other }

class VehicleDocument {
  const VehicleDocument({
    required this.type,
    required this.name,
    this.number = '',
    this.expiration,
    this.filePath,
  });

  final String type;
  final String name;
  final String number;
  final DateTime? expiration;
  final String? filePath;
}

class Vehicle implements Entity {
  const Vehicle({
    required this.id,
    required this.registrationNumber,
    required this.brand,
    required this.model,
    required this.manufacturingYear,
    required this.category,
    required this.vin,
    required this.color,
    required this.fuelType,
    required this.currentMileage,
    required this.status,
    this.engineCapacity,
    this.horsepower,
    this.transmission = TransmissionType.manual,
    this.maximumAuthorizedWeight,
    this.emptyWeight,
    this.seats,
    this.fuelTankCapacity,
    this.documents = const [],
    this.notes = '',
  });

  @override
  final String id;
  final String registrationNumber;
  final String brand;
  final String model;
  final int manufacturingYear;
  final String category;
  final String vin;
  final String color;
  final FuelType fuelType;
  final int currentMileage;
  final VehicleStatus status;
  final double? engineCapacity;
  final int? horsepower;
  final TransmissionType transmission;
  final double? maximumAuthorizedWeight;
  final double? emptyWeight;
  final int? seats;
  final double? fuelTankCapacity;
  final List<VehicleDocument> documents;
  final String notes;

  String get displayName => '$brand $model';

  bool get isArchived => status == VehicleStatus.archived;

  Vehicle copyWith({
    int? currentMileage,
    VehicleStatus? status,
    List<VehicleDocument>? documents,
  }) =>
      Vehicle(
        id: id,
        registrationNumber: registrationNumber,
        brand: brand,
        model: model,
        manufacturingYear: manufacturingYear,
        category: category,
        vin: vin,
        color: color,
        fuelType: fuelType,
        currentMileage: currentMileage ?? this.currentMileage,
        status: status ?? this.status,
        engineCapacity: engineCapacity,
        horsepower: horsepower,
        transmission: transmission,
        maximumAuthorizedWeight: maximumAuthorizedWeight,
        emptyWeight: emptyWeight,
        seats: seats,
        fuelTankCapacity: fuelTankCapacity,
        documents: documents ?? this.documents,
        notes: notes,
      );
}

class VehicleAlert {
  const VehicleAlert({
    required this.vehicle,
    required this.document,
    required this.severity,
  });

  final Vehicle vehicle;
  final VehicleDocument document;
  final VehicleAlertSeverity severity;
}

enum VehicleAlertSeverity { expired, critical, warning }

String vehicleStatusLabel(VehicleStatus status) => switch (status) {
      VehicleStatus.active => 'Active',
      VehicleStatus.maintenance => 'In maintenance',
      VehicleStatus.outOfService => 'Out of service',
      VehicleStatus.archived => 'Archived',
    };

String fuelTypeLabel(FuelType type) => switch (type) {
      FuelType.petrol => 'Petrol',
      FuelType.diesel => 'Diesel',
      FuelType.hybrid => 'Hybrid',
      FuelType.electric => 'Electric',
      FuelType.lpg => 'LPG',
      FuelType.other => 'Other',
    };

String transmissionLabel(TransmissionType type) => switch (type) {
      TransmissionType.manual => 'Manual',
      TransmissionType.automatic => 'Automatic',
      TransmissionType.cvt => 'CVT',
      TransmissionType.other => 'Other',
    };
