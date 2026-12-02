import '../../../core/domain/crud.dart';

class ServiceRecord implements Entity {
  const ServiceRecord({
    required this.id,
    required this.title,
    required this.date,
    required this.odometer,
    required this.cost,
    this.nextDate,
  });
  @override
  final String id;
  final String title;
  final DateTime date;
  final int odometer;
  final double cost;
  final DateTime? nextDate;
}
