import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/avatar.dart';
import '../../../core/presentation/toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../dashboard/domain/insights.dart';
import '../../trips/domain/trip.dart';
import '../../trips/presentation/payment_chip.dart';
import 'client_form.dart';

class ClientDetailPage extends StatelessWidget {
  const ClientDetailPage(this.deps, this.clientId, {super.key});
  final AppDeps deps;
  final String clientId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(
            [deps.clients, deps.trips, deps.fuel, deps.service]),
        builder: (ctx, _) {
          final l10n = AppLocalizations.of(ctx);
          final found = deps.clients.items.where((c) => c.id == clientId);
          if (found.isEmpty) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(l10n.clientNotFound)),
            );
          }

          final client = found.first;
          final insights = BuildInsights()(
            fuel: deps.fuel.items,
            trips: deps.trips.items,
            service: deps.service.items,
            drivers: deps.drivers.items,
            clients: deps.clients.items,
          );
          final stat = insights.clientStats
              .where((item) => item.id == clientId)
              .firstOrNull;
          final trips = deps.trips.items
              .where((trip) => trip.clientId == clientId)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
          final colors = Theme.of(ctx).colorScheme;
          final numberFormat = NumberFormat('#,##0.##', l10n.localeName);
          final byRevenue = stat?.hasFee ?? false;
          final series = stat == null
              ? List.filled(6, 0.0)
              : (byRevenue ? stat.monthlyRevenue : stat.monthlyKm);

          return Scaffold(
            appBar: AppBar(
              title: Text(client.name),
              actions: [
                IconButton(
                  tooltip: l10n.edit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final updated = await clientForm(ctx, client);
                    if (updated != null) {
                      await deps.clients.save(updated);
                      if (ctx.mounted) showToast(ctx, l10n.changesSaved);
                    }
                  },
                ),
              ],
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            InitialsAvatar(client.name),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(client.name,
                                      style:
                                          Theme.of(ctx).textTheme.titleLarge),
                                  if (client.phone.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(client.phone,
                                        style:
                                            Theme.of(ctx).textTheme.bodyMedium),
                                  ],
                                ],
                              ),
                            ),
                            if (stat != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  l10n.tripCount(stat.trips),
                                  style: TextStyle(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (client.notes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.notes_outlined),
                          title: Text(l10n.notes),
                          subtitle: Text(client.notes),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: wide ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: wide ? 1.45 : 1.6,
                      children: [
                        _K(
                          l10n.tripLabel,
                          '${stat?.trips ?? 0}',
                          stat == null
                              ? ''
                              : l10n.average(stat.avgKm.toStringAsFixed(0)),
                        ),
                        _K(
                          l10n.distance,
                          l10n.kilometers(numberFormat.format(stat?.km ?? 0)),
                          '',
                        ),
                        _K(
                          l10n.revenue,
                          stat?.hasFee == true
                              ? numberFormat.format(stat!.revenue)
                              : '—',
                          stat?.hasFee == true
                              ? (stat!.unpaid > 0
                                  ? l10n.unpaidAmount(
                                      numberFormat.format(stat.unpaid))
                                  : l10n.allCollected)
                              : l10n.addFeesOnTrips,
                        ),
                        _K(
                          l10n.estProfit,
                          stat?.profit == null
                              ? '—'
                              : numberFormat.format(stat!.profit),
                          stat?.margin == null
                              ? l10n.needsFeeFuelData
                              : l10n.profitMargin(
                                  stat!.margin!.toStringAsFixed(0)),
                          color: (stat?.profit ?? 0) < 0 ? colors.error : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _SectionTitle(
                      title: byRevenue
                          ? l10n.revenueByMonth
                          : l10n.distanceByMonth,
                    ),
                    const SizedBox(height: 8),
                    _Bars(
                      series,
                      insights.months.map((month) => month.month).toList(),
                      colors.primary,
                      l10n.localeName,
                    ),
                    const SizedBox(height: 20),
                    _SectionTitle(
                      title: l10n.recentTrips,
                      trailing: Text(
                        l10n.tripCount(trips.length),
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (trips.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(child: Text(l10n.noTripsForClient)),
                        ),
                      )
                    else
                      for (final trip in trips)
                        _TripCard(
                          trip: trip,
                          date: DateFormat.yMMMd(l10n.localeName)
                              .format(trip.date),
                          numberFormat: numberFormat,
                          onPaymentTap: () => togglePaid(ctx, deps.trips, trip),
                        ),
                  ],
                );
              },
            ),
          );
        },
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.date,
    required this.numberFormat,
    required this.onPaymentTap,
  });
  final Trip trip;
  final String date;
  final NumberFormat numberFormat;
  final VoidCallback onPaymentTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.route_outlined, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${trip.from} → ${trip.to}',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 3),
                  Text(date, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.kilometers(trip.distanceKm.toStringAsFixed(0))),
                if (trip.fee != null) ...[
                  Text(numberFormat.format(trip.fee),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  PaymentChip(
                    paid: trip.paid,
                    onTap: onPaymentTap,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _K extends StatelessWidget {
  const _K(this.label, this.value, this.sub, {this.color});
  final String label, value, sub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: colors.outline, fontSize: 12)),
            FittedBox(
              child: Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold, color: color),
              ),
            ),
            Text(sub, style: TextStyle(color: colors.outline, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars(this.values, this.months, this.color, this.localeName);
  final List<double> values;
  final List<DateTime> months;
  final Color color;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final max = values.fold<double>(0, (a, b) => a > b ? a : b);
    final scale = max == 0 ? 0.0 : 100 / max;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        values[i] == 0 ? '' : values[i].toStringAsFixed(0),
                        style: const TextStyle(fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 26,
                          height: values[i] * scale,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat.MMM(localeName).format(months[i]),
                        style: TextStyle(fontSize: 11, color: colors.outline),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
