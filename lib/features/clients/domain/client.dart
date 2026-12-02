import '../../../core/domain/crud.dart';

class Client implements Entity {
  const Client(
      {required this.id,
      required this.name,
      required this.phone,
      required this.notes});
  @override
  final String id;
  final String name, phone, notes;
}
