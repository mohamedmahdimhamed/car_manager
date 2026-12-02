import '../../../core/domain/crud.dart';

class Trip implements Entity {
  const Trip({
    required this.id,
    required this.date,
    required this.from,
    required this.to,
    required this.distanceKm,
    required this.driver,
    this.clientId,
    this.clientName,
    this.fee,
    this.paid = false,
  });
  @override
  final String id;
  final DateTime date;
  final String from, to, driver;
  final double distanceKm;
  final String? clientId; // null = no client
  final String? clientName;
  final double? fee; // amount billed, optional
  final bool paid; // has the client paid this trip?

  Trip copyWith({bool? paid}) => Trip(
        id: id,
        date: date,
        from: from,
        to: to,
        distanceKm: distanceKm,
        driver: driver,
        clientId: clientId,
        clientName: clientName,
        fee: fee,
        paid: paid ?? this.paid,
      );
}
