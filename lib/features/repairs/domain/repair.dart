import '../../../core/domain/crud.dart';

enum RepairCategory { mechanical, electrical }

enum RepairStatus { pending, inProgress, completed, cancelled }

enum RepairPaymentStatus { unpaid, partial, paid }

class RepairMaterial {
  const RepairMaterial({
    required this.id,
    required this.commonName,
    required this.technicalName,
    required this.reference,
    required this.brand,
    required this.quantity,
    required this.unitPrice,
    required this.supplier,
    required this.warranty,
  });

  final String id;
  final String commonName;
  final String technicalName;
  final String reference;
  final String brand;
  final int quantity;
  final double unitPrice;
  final String supplier;
  final String warranty;

  double get total => quantity * unitPrice;

  RepairMaterial copyWith({int? quantity, double? unitPrice}) => RepairMaterial(
        id: id,
        commonName: commonName,
        technicalName: technicalName,
        reference: reference,
        brand: brand,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        supplier: supplier,
        warranty: warranty,
      );
}

class Repair implements Entity {
  const Repair({
    required this.id,
    required this.vehicleName,
    required this.registration,
    required this.category,
    required this.repairDate,
    required this.mileage,
    required this.problem,
    required this.diagnosis,
    required this.status,
    required this.technicianName,
    required this.technicianContact,
    required this.workDescription,
    required this.laborDurationHours,
    required this.hourlyRate,
    required this.materials,
    required this.additionalExpenses,
    required this.discount,
    required this.taxPercent,
    required this.paymentStatus,
    required this.notes,
    this.nextMaintenanceDate,
    this.beforePhotos = const [],
    this.afterPhotos = const [],
    this.documents = const [],
  });

  @override
  final String id;
  final String vehicleName;
  final String registration;
  final RepairCategory category;
  final DateTime repairDate;
  final int mileage;
  final String problem;
  final String diagnosis;
  final RepairStatus status;
  final String technicianName;
  final String technicianContact;
  final String workDescription;
  final double laborDurationHours;
  final double hourlyRate;
  final List<RepairMaterial> materials;
  final double additionalExpenses;
  final double discount;
  final double taxPercent;
  final RepairPaymentStatus paymentStatus;
  final String notes;
  final DateTime? nextMaintenanceDate;
  final List<String> beforePhotos;
  final List<String> afterPhotos;
  final List<String> documents;

  double get materialsTotal =>
      materials.fold(0, (total, material) => total + material.total);
  double get laborTotal => laborDurationHours * hourlyRate;
  double get subtotal => materialsTotal + laborTotal + additionalExpenses;
  double get taxAmount => subtotal * taxPercent / 100;
  double get finalCost =>
      (subtotal + taxAmount - discount).clamp(0, double.infinity);

  Repair copyWith({
    RepairStatus? status,
    RepairPaymentStatus? paymentStatus,
    List<RepairMaterial>? materials,
    double? additionalExpenses,
    double? discount,
    double? taxPercent,
    List<String>? beforePhotos,
    List<String>? afterPhotos,
    List<String>? documents,
  }) =>
      Repair(
        id: id,
        vehicleName: vehicleName,
        registration: registration,
        category: category,
        repairDate: repairDate,
        mileage: mileage,
        problem: problem,
        diagnosis: diagnosis,
        status: status ?? this.status,
        technicianName: technicianName,
        technicianContact: technicianContact,
        workDescription: workDescription,
        laborDurationHours: laborDurationHours,
        hourlyRate: hourlyRate,
        materials: materials ?? this.materials,
        additionalExpenses: additionalExpenses ?? this.additionalExpenses,
        discount: discount ?? this.discount,
        taxPercent: taxPercent ?? this.taxPercent,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        notes: notes,
        nextMaintenanceDate: nextMaintenanceDate,
        beforePhotos: beforePhotos ?? this.beforePhotos,
        afterPhotos: afterPhotos ?? this.afterPhotos,
        documents: documents ?? this.documents,
      );
}

String repairCategoryLabel(RepairCategory category) => switch (category) {
      RepairCategory.mechanical => 'Mechanical',
      RepairCategory.electrical => 'Electrical',
    };

String repairStatusLabel(RepairStatus status) => switch (status) {
      RepairStatus.pending => 'Pending',
      RepairStatus.inProgress => 'In progress',
      RepairStatus.completed => 'Completed',
      RepairStatus.cancelled => 'Cancelled',
    };

String repairPaymentStatusLabel(RepairPaymentStatus status) => switch (status) {
      RepairPaymentStatus.unpaid => 'Unpaid',
      RepairPaymentStatus.partial => 'Partial',
      RepairPaymentStatus.paid => 'Paid',
    };
