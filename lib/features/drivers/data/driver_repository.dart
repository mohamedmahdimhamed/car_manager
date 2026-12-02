import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/data/local_crud_repository.dart';
import '../domain/driver.dart';

class DriverRepository extends LocalCrudRepository<Driver> {
  DriverRepository(SharedPreferences p) : super(p, 'drivers', _from, _to);

  static Driver _from(Map<String, dynamic> m) => Driver(
        id: m['id'],
        name: m['name'],
        phone: m['phone'] ?? '',
        licenseNo: m['license'],
        licenseExpiry: DateTime.parse(m['expiry']),
      );

  static Map<String, dynamic> _to(Driver e) => {
        'id': e.id,
        'name': e.name,
        'phone': e.phone,
        'license': e.licenseNo,
        'expiry': e.licenseExpiry.toIso8601String(),
      };
}
