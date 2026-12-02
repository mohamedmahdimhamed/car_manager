import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/di.dart';
import '../../clients/presentation/client_detail_page.dart';
import '../../../core/presentation/car_illustration.dart';
import '../../../core/presentation/toast.dart';
import '../domain/insights.dart';
import '../../../l10n/app_localizations.dart';

final _build = BuildInsights();

class DashboardPage extends StatelessWidget {
  const DashboardPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myCar),
        actions: [
          ListenableBuilder(
            listenable: deps.theme,
            builder: (ctx, _) => IconButton(
              tooltip: l10n.theme,
              icon: Icon(deps.theme.icon),
              onPressed: () {
                deps.theme.cycle();
                showToast(ctx, 'Theme: ${deps.theme.label}',
                    icon: deps.theme.icon);
              },
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [deps.fuel, deps.trips, deps.service, deps.drivers, deps.clients]),
        builder: (context, _) {
          final i = _build(
            fuel: deps.fuel.items,
            trips: deps.trips.items,
            service: deps.service.items,
            drivers: deps.drivers.items,
            clients: deps.clients.items,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _Hero(i),
              const SizedBox(height: 16),
              _Section(l10n.whatNeedsAttention),
              for (final x in i.insights) _InsightTile(x),
              const SizedBox(height: 8),
              _Section(l10n.keyNumbers),
              _Kpis(i),
              const SizedBox(height: 16),
              _Section(l10n.spendingLastSixMonths),
              _SpendChart(i.months),
              if (i.clientStats.isNotEmpty) ...[
                const SizedBox(height: 16),
                _Section(l10n.tripsByClient),
                _ClientStats(
                  i.clientStats,
                  (id) => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ClientDetailPage(deps, id))),
                ),
              ],
              if (i.kmByDriver.isNotEmpty) ...[
                const SizedBox(height: 16),
                _Section(l10n.distanceByDriver),
                _DriverBars(i.kmByDriver),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _Hero extends StatelessWidget {
  const _Hero(this.i);
  final Insights i;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = cs.onPrimary;
    final delta = i.monthDeltaPct;
    final up = (delta ?? 0) > 0;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, cs.primary.withValues(alpha: 0.72)]),
      ),
      child: Stack(children: [
        Positioned(
          right: 6,
          top: 12,
          child: Opacity(
              opacity: 0.25, child: CarIllustration(size: 130, color: on)),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${DateFormat.MMMM().format(i.current.month)} spending',
                style: TextStyle(color: on.withValues(alpha: 0.85))),
            const SizedBox(height: 6),
            Text(i.current.total.toStringAsFixed(2),
                style: TextStyle(
                    color: on, fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (delta != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: on.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(up ? Icons.trending_up : Icons.trending_down,
                      size: 16, color: on),
                  const SizedBox(width: 4),
                  Text('${delta.abs().toStringAsFixed(0)}% vs last month',
                      style: TextStyle(color: on, fontSize: 12)),
                ]),
              ),
            const SizedBox(height: 8),
            Text(
                'Diesel ${i.current.fuel.toStringAsFixed(0)}  ·  Service ${i.current.service.toStringAsFixed(0)}',
                style:
                    TextStyle(color: on.withValues(alpha: 0.85), fontSize: 12)),
            if (i.current.revenue > 0) ...[
              const SizedBox(height: 10),
              Text(
                  'Revenue ${i.current.revenue.toStringAsFixed(0)}  ·  Net ${i.current.net.toStringAsFixed(0)}',
                  style: TextStyle(color: on, fontWeight: FontWeight.w600)),
            ],
            if (i.unpaidCount > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: on.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.schedule, size: 16, color: on),
                  const SizedBox(width: 6),
                  Text(
                      'To collect ${i.unpaidTotal.toStringAsFixed(0)} · ${i.unpaidCount} unpaid trip(s)',
                      style: TextStyle(
                          color: on,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ]),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile(this.x);
  final Insight x;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (x.severity) {
      Severity.critical => (
          cs.errorContainer,
          cs.onErrorContainer,
          Icons.error_outline
        ),
      Severity.warning => (
          cs.tertiaryContainer,
          cs.onTertiaryContainer,
          Icons.warning_amber_rounded
        ),
      Severity.info => (
          cs.secondaryContainer,
          cs.onSecondaryContainer,
          Icons.lightbulb_outline
        ),
      Severity.good => (
          cs.primaryContainer,
          cs.onPrimaryContainer,
          Icons.check_circle_outline
        ),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: fg),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(x.title,
                style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(x.detail,
                style:
                    TextStyle(color: fg.withValues(alpha: 0.9), fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis(this.i);
  final Insights i;
  String _f(double? v, int d, [String s = '']) =>
      v == null ? '—' : '${v.toStringAsFixed(d)}$s';
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.45,
      children: [
        _Kpi(Icons.payments_outlined, 'Cost per km', _f(i.costPerKm, 2),
            'diesel + service'),
        _Kpi(
            Icons.speed_outlined,
            'Consumption',
            _f(i.l100, 1, ' L'),
            i.lastL100 == null
                ? 'per 100 km'
                : 'last tank ${_f(i.lastL100, 1)}'),
        _Kpi(
            Icons.local_gas_station_outlined,
            'Avg diesel price',
            _f(i.avgPrice, 2),
            i.lastPrice == null ? 'per liter' : 'last ${_f(i.lastPrice, 2)}'),
        _Kpi(Icons.route_outlined, 'Distance', _f(i.totalKm, 0, ' km'),
            'tracked'),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.icon, this.label, this.value, this.sub);
  final IconData icon;
  final String label, value, sub;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(label,
                      style: TextStyle(color: cs.outline, fontSize: 12))),
            ]),
            FittedBox(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            Text(sub, style: TextStyle(color: cs.outline, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _SpendChart extends StatelessWidget {
  const _SpendChart(this.months);
  final List<MonthCost> months;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final max =
        months.map((m) => m.total).fold<double>(0, (a, b) => a > b ? a : b);
    final scale = max == 0 ? 0.0 : 100 / max;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(children: [
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final m in months)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(m.total == 0 ? '' : m.total.toStringAsFixed(0),
                            style: const TextStyle(fontSize: 10)),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SizedBox(
                            width: 26,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                      height: m.service * scale,
                                      color: cs.tertiary),
                                  Container(
                                      height: m.fuel * scale,
                                      color: cs.primary),
                                ]),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(DateFormat.MMM().format(m.month),
                            style: TextStyle(fontSize: 11, color: cs.outline)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Dot(cs.primary, 'Diesel'),
            const SizedBox(width: 16),
            _Dot(cs.tertiary, 'Service'),
          ]),
        ]),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color, this.label);
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);
}

class _DriverBars extends StatelessWidget {
  const _DriverBars(this.km);
  final Map<String, double> km;
  @override
  Widget build(BuildContext context) {
    final entries = km.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final max = entries.first.value;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.key),
                          Text('${e.value.toStringAsFixed(0)} km',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                        ]),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                          value: max == 0 ? 0 : e.value / max, minHeight: 8),
                    ),
                  ]),
            ),
        ]),
      ),
    );
  }
}

class _ClientStats extends StatelessWidget {
  const _ClientStats(this.stats, this.onTap);
  final List<ClientStat> stats;
  final void Function(String id) onTap;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = stats.fold<double>(0, (s, c) => s + c.km);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(children: [
          for (final c in stats.take(6))
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: c.id.isEmpty ? null : () => onTap(c.id),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(c.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: c.id.isEmpty ? cs.outline : null)),
                        ),
                        Text('${c.km.toStringAsFixed(0)} km',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        if (c.id.isNotEmpty)
                          Icon(Icons.chevron_right,
                              size: 18, color: cs.outline),
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                            value: total == 0 ? 0 : c.km / total, minHeight: 8),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${c.trips} trips  ·  avg ${c.avgKm.toStringAsFixed(0)} km  ·  '
                        '${total == 0 ? 0 : (c.km / total * 100).toStringAsFixed(0)}% of distance',
                        style: TextStyle(fontSize: 11, color: cs.outline),
                      ),
                      if (c.unpaid > 0)
                        Text(
                            'Unpaid ${c.unpaid.toStringAsFixed(0)} (${c.unpaidCount} trips)',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: cs.error)),
                      if (c.hasFee)
                        Text(
                          'Revenue ${c.revenue.toStringAsFixed(0)}'
                          '${c.profit == null ? '' : '  ·  est. profit ${c.profit!.toStringAsFixed(0)}'}'
                          '${c.margin == null ? '' : ' (${c.margin!.toStringAsFixed(0)}%)'}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  (c.profit ?? 0) < 0 ? cs.error : cs.primary),
                        )
                      else if (c.estCost != null)
                        Text('Est. cost ${c.estCost!.toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 11, color: cs.outline)),
                    ]),
              ),
            ),
        ]),
      ),
    );
  }
}
