import '../../../core/domain/crud.dart';

enum FuelPaymentMethod { cash, card, bankTransfer, mobilePayment, other }

class FuelLog implements Entity {
  const FuelLog({
    required this.id,
    required this.date,
    required this.liters,
    required this.pricePerLiter,
    required this.odometer,
    required this.station,
    this.vehicleId = '',
    this.vehicleName = '',
    this.fuelType = '',
    this.paymentMethod = FuelPaymentMethod.cash,
    this.receiptPath,
    this.notes = '',
  });
  @override
  final String id;
  final DateTime date;
  final double liters, pricePerLiter;
  final int odometer;
  final String station;
  final FuelPaymentMethod paymentMethod;
  final String vehicleId;
  final String vehicleName;
  final String fuelType;
  final String notes;
  final String? receiptPath;
  double get total => liters * pricePerLiter;
}
