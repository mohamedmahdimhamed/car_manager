import '../../clients/domain/client.dart';
import '../../drivers/domain/driver.dart';
import '../../maintenance/domain/service_record.dart';
import '../../trips/domain/trip.dart';

class Reminder {
  const Reminder(this.title, this.body, this.when, {this.weekly = false});
  final String title, body;
  final DateTime when;
  final bool weekly;
}

abstract class ReminderScheduler {
  Future<void> sync(List<Reminder> reminders);
}

/// Use case: decides which phone notifications should exist right now.
class BuildReminders {
  List<Reminder> call({
    required List<Trip> trips,
    required List<ServiceRecord> service,
    required List<Driver> drivers,
    required List<Client> clients,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    DateTime at9(DateTime d) => DateTime(d.year, d.month, d.day, 9);
    DateTime nextMorning() {
      final t = at9(n);
      return t.isAfter(n) ? t : t.add(const Duration(days: 1));
    }

    DateTime endOf(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59);
    final out = <Reminder>[];

    // Unpaid trips: one weekly digest until everything is collected.
    final unpaid = trips.where((t) => t.fee != null && !t.paid).toList();
    if (unpaid.isNotEmpty) {
      final byClient = <String, double>{};
      for (final t in unpaid) {
        byClient[t.clientId ?? ''] = (byClient[t.clientId ?? ''] ?? 0) + t.fee!;
      }
      final top = byClient.entries.reduce((a, b) => a.value >= b.value ? a : b);
      final name = clients.where((c) => c.id == top.key).map((c) => c.name).firstOrNull;
      final total = unpaid.fold<double>(0, (s, t) => s + t.fee!);
      out.add(Reminder(
        'Unpaid trips to collect',
        '${unpaid.length} trip(s) unpaid, ${total.toStringAsFixed(0)} in total'
        '${name == null ? '' : ' (largest: $name ${top.value.toStringAsFixed(0)})'}.',
        nextMorning(),
        weekly: true,
      ));
    }

    // Services due: 3 days before.
    for (final s in service) {
      final next = s.nextDate;
      if (next == null || endOf(next).isBefore(n)) continue;
      final done = service.any(
          (o) => o.title.toLowerCase() == s.title.toLowerCase() && o.date.isAfter(s.date));
      if (done) continue;
      var when = at9(next.subtract(const Duration(days: 3)));
      if (!when.isAfter(n)) when = nextMorning();
      if (when.isAfter(endOf(next))) continue;
      out.add(Reminder('Service due soon', '${s.title} is due on ${next.day}/${next.month}/${next.year}.', when));
    }

    // Licenses: 14 days before expiry.
    for (final d in drivers) {
      if (endOf(d.licenseExpiry).isBefore(n)) continue;
      var when = at9(d.licenseExpiry.subtract(const Duration(days: 14)));
      if (!when.isAfter(n)) when = nextMorning();
      if (when.isAfter(endOf(d.licenseExpiry))) continue;
      out.add(Reminder('License expiring',
          '${d.name}\'s license expires on ${d.licenseExpiry.day}/${d.licenseExpiry.month}/${d.licenseExpiry.year}.', when));
    }
    return out;
  }
}
