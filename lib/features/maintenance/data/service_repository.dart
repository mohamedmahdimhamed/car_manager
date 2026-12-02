import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/data/local_crud_repository.dart';
import '../domain/service_record.dart';

class ServiceRepository extends LocalCrudRepository<ServiceRecord> {
  ServiceRepository(SharedPreferences p) : super(p, 'maintenance', _from, _to);

  static ServiceRecord _from(Map<String, dynamic> m) => ServiceRecord(
        id: m['id'],
        title: m['title'],
        date: DateTime.parse(m['date']),
        odometer: m['odo'],
        cost: (m['cost'] as num).toDouble(),
        nextDate: m['next'] == null ? null : DateTime.parse(m['next']),
      );

  static Map<String, dynamic> _to(ServiceRecord e) => {
        'id': e.id,
        'title': e.title,
        'date': e.date.toIso8601String(),
        'odo': e.odometer,
        'cost': e.cost,
        'next': e.nextDate?.toIso8601String(),
      };
}
