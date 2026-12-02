import '../../../core/domain/crud.dart';

class Driver implements Entity {
  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.licenseNo,
    required this.licenseExpiry,
  });
  @override
  final String id;
  final String name, phone, licenseNo;
  final DateTime licenseExpiry;
}
