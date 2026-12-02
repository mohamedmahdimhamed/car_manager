import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/di.dart';
import '../../../core/presentation/crud_page.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/poultry_records.dart';
import 'poultry_forms.dart';

class PoultryBatchPage extends StatelessWidget {
  const PoultryBatchPage(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable:
            Listenable.merge([deps.poultryBatches, deps.poultryMortalities]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final deathsByBatch = <String, int>{};
          for (final death in deps.poultryMortalities.items) {
            deathsByBatch.update(
              death.batchId,
              (count) => count + death.count,
              ifAbsent: () => death.count,
            );
          }
          return CrudPage<PoultryBatch>(
            title: l10n.batches,
            icon: Icons.egg_alt_outlined,
            emptyText: l10n.noBatches,
            controller: deps.poultryBatches,
            titleOf: (batch) => batch.name,
            subtitleOf: (batch) {
              final age = batch.ageInDays;
              final remaining =
                  batch.initialBirds - (deathsByBatch[batch.id] ?? 0);
              final status = !batch.isActive
                  ? l10n.cycleCompleted(batch.durationInDays)
                  : batch.isOverdue
                      ? l10n.cycleOverdue
                      : batch.isInSaleWindow
                          ? l10n.saleWindowOpen
                          : l10n.daysUntilEligible(age >= 38 ? 0 : 38 - age);
              final ageLabel = batch.isActive ? l10n.cycleDay(age) : status;
              return '$ageLabel · ${l10n.remainingBirds}: $remaining'
                  ' · ${DateFormat.yMMMd(l10n.localeName).format(batch.startDate)}'
                  '${batch.isActive ? ' · $status' : ''}';
            },
            onForm: poultryBatchForm,
          );
        },
      );
}
