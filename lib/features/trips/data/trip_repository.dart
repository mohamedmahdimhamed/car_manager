import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/data/local_crud_repository.dart';
import '../domain/trip.dart';

class TripRepository extends LocalCrudRepository<Trip> {
  TripRepository(SharedPreferences p) : super(p, 'trips', _from, _to);

  static Trip _from(Map<String, dynamic> m) => Trip(
        id: m['id'],
        date: DateTime.parse(m['date']),
        from: m['from'],
        to: m['to'],
        distanceKm: (m['km'] as num).toDouble(),
        driver: m['driver'] ?? '',
        clientId: m['client'],
        clientName: m['clientName'],
        fee: (m['fee'] as num?)?.toDouble(),
        paid: m['paid'] ?? false,
      );

  static Map<String, dynamic> _to(Trip e) => {
        'id': e.id,
        'date': e.date.toIso8601String(),
        'from': e.from,
        'to': e.to,
        'km': e.distanceKm,
        'driver': e.driver,
        'client': e.clientId,
        'clientName': e.clientName,
        'fee': e.fee,
        'paid': e.paid,
      };
}
