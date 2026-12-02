import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/data/local_crud_repository.dart';
import '../domain/fuel_log.dart';

class FuelRepository extends LocalCrudRepository<FuelLog> {
  FuelRepository(SharedPreferences p) : super(p, 'fuel', _from, _to);

  static FuelLog _from(Map<String, dynamic> m) => FuelLog(
        id: m['id'],
        date: DateTime.parse(m['date']),
        liters: (m['liters'] as num).toDouble(),
        pricePerLiter: (m['price'] as num).toDouble(),
        odometer: m['odo'],
        station: m['station'] ?? '',
        vehicleId: m['vehicleId'] ?? '',
        vehicleName: m['vehicleName'] ?? '',
        fuelType: m['fuelType'] ?? '',
        paymentMethod: FuelPaymentMethod.values
            .byName(m['paymentMethod'] as String? ?? 'cash'),
        receiptPath: m['receiptPath'],
        notes: m['notes'] ?? '',
      );

  static Map<String, dynamic> _to(FuelLog e) => {
        'id': e.id,
        'date': e.date.toIso8601String(),
        'liters': e.liters,
        'price': e.pricePerLiter,
        'odo': e.odometer,
        'station': e.station,
        'vehicleId': e.vehicleId,
        'vehicleName': e.vehicleName,
        'fuelType': e.fuelType,
        'paymentMethod': e.paymentMethod.name,
        'receiptPath': e.receiptPath,
        'notes': e.notes,
      };
}
