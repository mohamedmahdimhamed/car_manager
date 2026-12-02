import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/data/local_crud_repository.dart';
import '../domain/client.dart';

class ClientRepository extends LocalCrudRepository<Client> {
  ClientRepository(SharedPreferences p) : super(p, 'clients', _from, _to);

  static Client _from(Map<String, dynamic> m) => Client(
      id: m['id'],
      name: m['name'],
      phone: m['phone'] ?? '',
      notes: m['notes'] ?? '');

  static Map<String, dynamic> _to(Client e) =>
      {'id': e.id, 'name': e.name, 'phone': e.phone, 'notes': e.notes};
}
