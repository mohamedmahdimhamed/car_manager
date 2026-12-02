import '../../clients/domain/client.dart';
import '../../drivers/domain/driver.dart';
import '../../fuel/domain/fuel_log.dart';
import '../../maintenance/domain/service_record.dart';
import '../../trips/domain/trip.dart';

enum Severity { critical, warning, info, good }

class Insight {
  const Insight(this.severity, this.title, this.detail);
  final Severity severity;
  final String title, detail;
}

class MonthCost {
  const MonthCost(this.month, this.fuel, this.service, [this.revenue = 0]);
  final DateTime month;
  final double fuel, service, revenue;
  double get total => fuel + service;
  double get net => revenue - total;
}

class ClientStat {
  const ClientStat({
    required this.id,
    required this.name,
    required this.trips,
    required this.km,
    required this.lastTrip,
    required this.revenue,
    required this.unpaid,
    required this.unpaidCount,
    this.oldestUnpaid,
    required this.hasFee,
    required this.monthlyKm,
    required this.monthlyRevenue,
    this.estCost,
  });
  final String id, name; // id '' = trips without a client
  final int trips;
  final double km, revenue, unpaid;
  final int unpaidCount;
  final DateTime? oldestUnpaid;
  final bool hasFee; // at least one trip has a fee
  final DateTime lastTrip;
  final double? estCost; // km x cost-per-km
  final List<double> monthlyKm, monthlyRevenue; // last 6 months, oldest first
  double get avgKm => trips == 0 ? 0 : km / trips;
  double? get profit =>
      (estCost == null || !hasFee) ? null : revenue - estCost!;
  double? get margin =>
      (profit == null || revenue <= 0) ? null : profit! / revenue * 100;
}

class Insights {
  const Insights({
    required this.clientStats,
    required this.months,
    required this.insights,
    required this.kmByDriver,
    this.costPerKm,
    this.l100,
    this.lastL100,
    this.avgPrice,
    this.lastPrice,
    this.totalKm = 0,
    this.unpaidTotal = 0,
    this.unpaidCount = 0,
  });
  final List<MonthCost> months; // oldest -> current
  final List<Insight> insights; // sorted by severity
  final Map<String, double> kmByDriver;
  final List<ClientStat> clientStats; // sorted by km desc
  final double? costPerKm, l100, lastL100, avgPrice, lastPrice;
  final double totalKm, unpaidTotal;
  final int unpaidCount;

  MonthCost get current => months.last;
  MonthCost get previous => months[months.length - 2];
  double? get monthDeltaPct => previous.total == 0
      ? null
      : (current.total - previous.total) / previous.total * 100;
}

double _sum<T>(Iterable<T> i, double Function(T) f) =>
    i.fold(0.0, (s, e) => s + f(e));

/// Use case: turns raw logs into decision-ready numbers and recommendations.
class BuildInsights {
  Insights call({
    required List<FuelLog> fuel,
    required List<Trip> trips,
    required List<ServiceRecord> service,
    required List<Driver> drivers,
    required List<Client> clients,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    bool same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;

    final months = <MonthCost>[
      for (var i = 5; i >= 0; i--)
        () {
          final mo = DateTime(n.year, n.month - i);
          return MonthCost(
            mo,
            _sum(fuel.where((f) => same(f.date, mo)), (f) => f.total),
            _sum(service.where((s) => same(s.date, mo)), (s) => s.cost),
            _sum(trips.where((t) => same(t.date, mo)), (t) => t.fee ?? 0),
          );
        }(),
    ];

    // ---- consumption (full-tank method) ----
    final fs = [...fuel]..sort((a, b) => a.odometer.compareTo(b.odometer));
    final seg = <double>[];
    for (var i = 1; i < fs.length; i++) {
      final d = fs[i].odometer - fs[i - 1].odometer;
      if (d > 0) seg.add(fs[i].liters / d * 100);
    }
    final span = fs.length >= 2 ? fs.last.odometer - fs.first.odometer : 0;
    final l100 =
        span > 0 ? _sum(fs.skip(1), (f) => f.liters) / span * 100 : null;

    double? costPerKm;
    if (span > 0) {
      final dates = fs.map((f) => f.date).toList()..sort();
      final svc = _sum(
        service.where((s) =>
            !s.date.isBefore(dates.first) && !s.date.isAfter(dates.last)),
        (s) => s.cost,
      );
      costPerKm = (_sum(fs.skip(1), (f) => f.total) + svc) / span;
    }

    // ---- trips by client ----
    final names = {for (final c in clients) c.id: c.name};
    final grouped = <String, List<Trip>>{};
    final manualNames = <String, String>{};
    for (final t in trips) {
      final registeredName = names[t.clientId];
      final name = registeredName ?? t.clientName?.trim() ?? '';
      final k = registeredName != null
          ? t.clientId!
          : name.isEmpty
              ? ''
              : 'manual:${name.toLowerCase()}';
      if (k.isNotEmpty && registeredName == null) manualNames[k] = name;
      (grouped[k] ??= []).add(t);
    }
    final cpk = costPerKm;
    ClientStat statFor(String id, List<Trip> ts) {
      List<double> perMonth(double Function(Trip) f) => [
            for (final m in months)
              _sum(ts.where((t) => same(t.date, m.month)), f),
          ];
      final km = _sum(ts, (t) => t.distanceKm);
      final up = ts.where((t) => t.fee != null && !t.paid).toList();
      return ClientStat(
        id: id,
        name: id.isEmpty ? 'No client' : names[id] ?? manualNames[id] ?? id,
        trips: ts.length,
        km: km,
        lastTrip: ts.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b),
        revenue: _sum(ts, (t) => t.fee ?? 0),
        hasFee: ts.any((t) => t.fee != null),
        unpaid: _sum(up, (t) => t.fee!),
        unpaidCount: up.length,
        oldestUnpaid: up.isEmpty
            ? null
            : up.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b),
        estCost: cpk == null ? null : km * cpk,
        monthlyKm: perMonth((t) => t.distanceKm),
        monthlyRevenue: perMonth((t) => t.fee ?? 0),
      );
    }

    final clientStats = [
      for (final e in grouped.entries) statFor(e.key, e.value)
    ]..sort((a, b) => b.km.compareTo(a.km));

    // ---- price ----
    final byDate = [...fuel]..sort((a, b) => a.date.compareTo(b.date));
    final lastPrice = byDate.isEmpty ? null : byDate.last.pricePerLiter;
    final liters = _sum(fuel, (f) => f.liters);
    final avgPrice = liters > 0 ? _sum(fuel, (f) => f.total) / liters : null;

    // ---- distance by driver ----
    final kmByDriver = <String, double>{};
    for (final t in trips) {
      final k = t.driver.isEmpty ? 'Unassigned' : t.driver;
      kmByDriver[k] = (kmByDriver[k] ?? 0) + t.distanceKm;
    }
    final tripKm = _sum(trips, (t) => t.distanceKm);

    // ---- recommendations ----
    final out = <Insight>[];
    final soon = n.add(const Duration(days: 30));
    String d(DateTime x) => '${x.day}/${x.month}/${x.year}';

    for (final s in service) {
      final next = s.nextDate;
      if (next == null) continue;
      final done = service.any((o) =>
          o.title.toLowerCase() == s.title.toLowerCase() &&
          o.date.isAfter(s.date));
      if (done) continue;
      if (next.isBefore(n)) {
        out.add(Insight(Severity.critical, '${s.title} is overdue',
            'Was due ${d(next)}. Book it now to avoid costlier repairs.'));
      } else if (next.isBefore(soon)) {
        out.add(Insight(Severity.warning, '${s.title} due soon',
            'Due ${d(next)} (${next.difference(n).inDays} days). Plan a slot this month.'));
      }
    }

    for (final dr in drivers) {
      if (dr.licenseExpiry.isBefore(n)) {
        out.add(Insight(Severity.critical, '${dr.name}: license expired',
            'Expired ${d(dr.licenseExpiry)}. Do not assign this driver until renewed.'));
      } else if (dr.licenseExpiry.isBefore(soon)) {
        out.add(Insight(Severity.warning, '${dr.name}: license expiring',
            'Expires ${d(dr.licenseExpiry)}. Remind them to renew.'));
      }
    }

    if (seg.length >= 3) {
      final base = seg.sublist(0, seg.length - 1).reduce((a, b) => a + b) /
          (seg.length - 1);
      final pct = (seg.last - base) / base * 100;
      if (pct > 10) {
        out.add(Insight(
            Severity.warning,
            'Consumption up ${pct.toStringAsFixed(0)}%',
            'Last tank: ${seg.last.toStringAsFixed(1)} L/100km vs usual ${base.toStringAsFixed(1)}. '
                'Check tire pressure, air filter and driving style.'));
      } else if (pct < -8) {
        out.add(Insight(Severity.good, 'Consumption improving',
            'Last tank used ${(-pct).toStringAsFixed(0)}% less than your usual.'));
      }
    }

    if (fuel.length >= 3 && lastPrice != null && avgPrice != null) {
      final pct = (lastPrice - avgPrice) / avgPrice * 100;
      if (pct > 5) {
        out.add(Insight(
            Severity.info,
            'Diesel is ${pct.toStringAsFixed(0)}% above your average',
            'Fill only what you need, or compare stations.'));
      } else if (pct < -5) {
        out.add(Insight(
            Severity.good,
            'Diesel is ${(-pct).toStringAsFixed(0)}% below your average',
            'Good moment to fill up.'));
      }
    }

    final cur = months.last, prev = months[months.length - 2];
    if (prev.total > 0 && cur.total > prev.total * 1.2) {
      out.add(Insight(Severity.warning, 'Spending already above last month',
          '${cur.total.toStringAsFixed(0)} vs ${prev.total.toStringAsFixed(0)} for the whole of last month.'));
    }

    final real = clientStats.where((c) => c.id.isNotEmpty).toList();
    for (final c in real) {
      final old = c.oldestUnpaid;
      if (c.unpaid > 0 && old != null) {
        final days = n.difference(old).inDays;
        out.add(Insight(
          days > 14
              ? Severity.critical
              : (days > 7 ? Severity.warning : Severity.info),
          '${c.name} owes you ${c.unpaid.toStringAsFixed(0)}',
          '${c.unpaidCount} unpaid trip(s), oldest $days days ago. Send a payment reminder.',
        ));
      }
    }
    for (final c in real) {
      final p = c.profit;
      if (p != null && c.revenue > 0 && p < 0) {
        out.add(Insight(Severity.warning, 'Losing money on ${c.name}',
            'Billed ${c.revenue.toStringAsFixed(0)} vs estimated cost ${c.estCost!.toStringAsFixed(0)}. Raise your rate or reduce trips.'));
      }
    }
    final prof = real
        .where((c) => c.profit != null && c.revenue > 0 && c.km > 0)
        .toList()
      ..sort((a, b) => (b.profit! / b.km).compareTo(a.profit! / a.km));
    if (prof.length >= 2) {
      out.add(Insight(
          Severity.good,
          'Most profitable: ${prof.first.name}',
          '${(prof.first.profit! / prof.first.km).toStringAsFixed(2)} profit per km vs '
              '${(prof.last.profit! / prof.last.km).toStringAsFixed(2)} for ${prof.last.name}. Prioritise it.'));
    }
    if (real.length >= 2 && tripKm > 0 && real.first.km / tripKm > 0.6) {
      out.add(Insight(
          Severity.info,
          '${real.first.name}: ${(real.first.km / tripKm * 100).toStringAsFixed(0)}% of your distance',
          'Your activity depends heavily on one client. Consider diversifying or securing a contract.'));
    }

    if (fuel.isEmpty && service.isEmpty && trips.isEmpty) {
      out.add(const Insight(Severity.info, 'Start tracking',
          'Add a fill-up and a trip to unlock cost per km and consumption trends.'));
    } else if (out.isEmpty) {
      out.add(const Insight(Severity.good, 'All clear',
          'No overdue services or expiring licenses.'));
    }
    out.sort((a, b) => a.severity.index.compareTo(b.severity.index));

    final unpaidTrips = trips.where((t) => t.fee != null && !t.paid).toList();
    return Insights(
      unpaidTotal: _sum(unpaidTrips, (t) => t.fee!),
      unpaidCount: unpaidTrips.length,
      months: months,
      insights: out,
      kmByDriver: kmByDriver,
      clientStats: clientStats,
      costPerKm: costPerKm,
      l100: l100,
      lastL100: seg.isEmpty ? null : seg.last,
      avgPrice: avgPrice,
      lastPrice: lastPrice,
      totalKm: span > 0 ? span.toDouble() : tripKm,
    );
  }
}
