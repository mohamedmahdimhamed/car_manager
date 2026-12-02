import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/drawer_menu_button.dart';
import '../../../core/presentation/toast.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';

class PoultryDashboardPage extends StatelessWidget {
  const PoultryDashboardPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: Text(l10n.appTitle),
        actions: [
          ListenableBuilder(
            listenable: deps.theme,
            builder: (context, _) => IconButton(
              tooltip: l10n.theme,
              icon: Icon(deps.theme.icon),
              onPressed: () {
                deps.theme.cycle();
                showToast(
                  context,
                  '${l10n.theme}: ${deps.theme.label}',
                  icon: deps.theme.icon,
                );
              },
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          deps.poultryBatches,
          deps.poultryCosts,
          deps.poultrySales,
          deps.poultryMortalities,
        ]),
        builder: (context, _) {
          final batches = deps.poultryBatches.items;
          final activeBatches =
              batches.where((batch) => batch.isActive).toList();
          final costs = deps.poultryCosts.items;
          final sales = deps.poultrySales.items;
          final mortalities = deps.poultryMortalities.items;
          final deathsByBatch = <String, int>{};
          for (final record in mortalities) {
            deathsByBatch.update(
              record.batchId,
              (count) => count + record.count,
              ifAbsent: () => record.count,
            );
          }
          final remainingBirds = activeBatches.fold<int>(
            0,
            (total, batch) =>
                total + batch.initialBirds - (deathsByBatch[batch.id] ?? 0),
          );
          final totalCosts =
              costs.fold<double>(0, (total, cost) => total + cost.total);
          final totalRevenue =
              sales.fold<double>(0, (total, sale) => total + sale.total);
          final outstanding = sales
              .where((sale) => !sale.paid)
              .fold<double>(0, (total, sale) => total + sale.total);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _CycleOverview(
                activeCount: activeBatches.length,
                remainingBirds: remainingBirds,
                totalCosts: totalCosts,
                totalRevenue: totalRevenue,
                outstanding: outstanding,
              ),
              const SizedBox(height: 18),
              Text(
                l10n.currentCycles,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (activeBatches.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(l10n.noActiveBatches),
                  ),
                )
              else
                for (final batch in activeBatches.reversed)
                  _BatchCard(
                    batch: batch,
                    remainingBirds:
                        batch.initialBirds - (deathsByBatch[batch.id] ?? 0),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _CycleOverview extends StatelessWidget {
  const _CycleOverview({
    required this.activeCount,
    required this.remainingBirds,
    required this.totalCosts,
    required this.totalRevenue,
    required this.outstanding,
  });

  final int activeCount;
  final int remainingBirds;
  final double totalCosts;
  final double totalRevenue;
  final double outstanding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary, cs.primary.withValues(alpha: 0.78)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cycleWindow,
            style: TextStyle(color: cs.onPrimary.withValues(alpha: 0.84)),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 26,
            runSpacing: 12,
            children: [
              _HeroValue(
                label: l10n.activeBatches,
                value: activeCount.toString(),
              ),
              _HeroValue(
                label: l10n.birdsRemaining,
                value: remainingBirds.toString(),
              ),
              _HeroValue(
                label: l10n.totalCosts,
                value: totalCosts.toStringAsFixed(2),
              ),
              _HeroValue(
                label: l10n.totalRevenue,
                value: totalRevenue.toStringAsFixed(2),
              ),
            ],
          ),
          if (outstanding > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: cs.onPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${l10n.outstandingPayments}: ${outstanding.toStringAsFixed(2)}',
                style: TextStyle(
                  color: cs.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroValue extends StatelessWidget {
  const _HeroValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onPrimary;
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: on.withValues(alpha: 0.78), fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: on,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({
    required this.batch,
    required this.remainingBirds,
  });

  final PoultryBatch batch;
  final int remainingBirds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final day = batch.ageInDays;
    final status = batch.isOverdue
        ? l10n.cycleOverdue
        : batch.isInSaleWindow
            ? l10n.saleWindowOpen
            : l10n.daysUntilEligible(day >= 38 ? 0 : 38 - day);
    final statusColor = batch.isOverdue
        ? cs.error
        : batch.isInSaleWindow
            ? cs.primary
            : cs.tertiary;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    batch.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  l10n.cycleDay(day),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${l10n.remainingBirds}: $remainingBirds'),
                Flexible(
                  child: Text(
                    status,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (day / 70).clamp(0, 1).toDouble(),
                minHeight: 8,
                color: statusColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.startDate}: ${DateFormat.yMMMd(l10n.localeName).format(batch.startDate)}'
              ' · ${batch.initialBirds} ${l10n.chicksCount}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
